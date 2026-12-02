LihFolk Vault V2 answers. Vault: C:/Users/Bruh/.claude/plugins/cache/lihfolk/lihfolk/2.5.0/LihFolk Vault V2 (python launcher: `python`). Read-only; nothing edited. Vault has no rebirth-specific content and no fire-prop recipe; those parts are marked "not in vault".

1. Budgets
- **Facts:** Hard limit 20,000 tris per mesh (Roblox docs). Small repeated prop (crate, lamp) 100 to 800 tris, multiplied by copies. Medium prop (stall, cart) 800 to 3,000 tris, one shared atlas. Phone scene 300k to 600k tris (rule of thumb). Measured stall pass: 2,400 tris (body 1,700, awning 300, crate 64 x 6), about 8 MeshParts, zero new textures; 12 stalls = 28,800 tris. Texture: 256 for 5-stud, 512 for 10-stud, 1024 for 20-stud (Roblox texture specs); 16-stud stall sits between, so use one shared 512 sheet, 1024 only for a hero. Instances: hub 2k to 10k, one prop under 50 (rule of thumb). Per zone from one project: 6,000 instances, 40 emitters, 12 lights (2 shadowed).
- **Gotchas:** Optimising triangles while draw calls explode; one unique texture per prop.
- **Sources:** Mesh Optimization for Mobile; Art Budgets - Triangles Draw Calls Memory; Modeling in Blender for Roblox; Modular Environment Kits.

2. Splitting into MeshParts
- **Facts:** One MeshPart per object per material slot (Modeling in Blender for Roblox). Merge pieces always seen together and sharing one texture (stall body). Keep repeated props as clones of one mesh. Instancing needs the same MeshContent and identical SurfaceAppearance; re-importing gives new ids and breaks it (Docs). Split large pieces for culling, about 50 to 150 studs per chunk (rule of thumb). Keep awning separate (different material). Draw calls carry "significant overhead" (Docs).
- **Gotchas:** Merging copies of one prop into a cluster destroys instancing.
- **Sources:** Mesh Optimization for Mobile (section 3); Art Budgets - Triangles Draw Calls Memory (Draw calls and instancing).

3. Studs
- **Facts:** A) stud normal map in SurfaceAppearance, zero geometry, tinted by part colour. B) baked stud overlay (AlphaMode Overlay on meshes, or Texture on Parts). C) baked modelled studs, heroes only. Real stud geometry costs about 20 triangles per stud face: never in game. Parameters from the enemy rebuild: stud 40 to 50 percent of cell, height 10 to 15 percent, lit rim x1.32, shade rim x0.62. Keep neon, glass and special metal smooth.
- **Gotchas:** Stud normal maps need UVs at cell scale; check the OpenGL convention.
- **Sources:** Voxel Art - Studs Outlines and Style Kits; Normal Maps and Detail Baking.

4. Outlines and painted textures
- **Facts:** Inverted hull (Solidify, flipped normals, black back-face material) doubles triangles and adds a draw; the reference project kept it out of game meshes (Docs/Measured). Highlight with FillTransparency 1, near-black OutlineColor, DepthMode Occluded. Highlight limit: 255 per client per Roblox docs (Oct 2026); older notes say 31; budget low either way. First Highlight costs up to 1 ms GPU on mobile; cost grows with screen coverage; adding or removing one triggers a geometry rebuild, so animate transparency instead. Cheap alternatives: part-seam lines in vertex colours, or value contrast. Painted assets: roughness near 1, metalness 0, subtle painted light, AO allowed.
- **Gotchas:** Dark albedo kills textures; keep luminance above about 0.06 to 0.085. TextureID wins over Material.
- **Sources:** Voxel Art - Studs Outlines and Style Kits; Highlights and Selection Effects; Hand-Painted and Stylized Texturing; Materials MaterialVariants and SurfaceAppearance.

5. MeshPart settings for decoration
- **Facts:** CollisionFidelity: Box for small props, Hull for convex, Default, PreciseConvexDecomposition only for walkable. Cannot change on a loaded part from script; use Properties or AssetService:CreateMeshPartAsync. Decor: CanCollide, CanTouch, CanQuery off (rule of thumb). RenderFidelity Automatic (Highest under 250 studs, Medium to 500, Lowest beyond); Precise only for landmarks. Workspace.MeshStreamingAndImprovedLoDs Enabled makes RenderFidelity ignored (Docs). CastShadow off on small props, Neon and moving decor (Measured convention). DoubleSided only on thin cloth or leaves; it costs fill. Anchored: not in vault.
- **Gotchas:** Precise collision everywhere; reset uploader PivotOffset to CFrame.new().
- **Sources:** Exporting and Validating Models for Roblox (section 6); Level of Detail and Model Streaming; Collision and Physics Geometry.

6. Export, import, SurfaceAppearance
- **Facts:** Use GLB for static props (one file, no unit scale fix); FBX for avatar/rigs. Blender 1 unit = 1 stud; apply transforms; GLB with Apply Modifiers on; +Y Up; Blender -Y front arrives as Roblox -Z (LookVector). Importer: Name the asset (GLB otherwise arrives as "Scene"), Scale Unit Studs, Merge Meshes off, Use Imported Pivot on, Upload off while iterating. Limits: one material per mesh, one UV set 0 to 1, png/jpg/tga/bmp, 4096 spec max, 1024 for UV maps, Marketplace 2048, watertight guideline. SurfaceAppearance: ColorMap/NormalMap/AlphaMode; normal maps OpenGL (flip green channel from DirectX); tangents exported; ResampleMode Pixelated for pixel art. Vertex colours only if used.
- **Gotchas:** FBX unit scale 100x errors; model 100x too big after FBX import.
- **Sources:** Exporting and Validating Models for Roblox; Exporting FBX vs GLB; 3D Importer Settings Reference; Normal Maps and Detail Baking.

7. Kit consistency
- **Facts:** Grid chosen first; one pivot rule per kit, origin on the ground; fronts toward Blender -Y; 1 stud = 1 unit; one palette and one trim sheet shared across kit; texel density checked with UV checker; bevels sized for distance (under 2 px at play distance is invisible); thick parts (over 0.2 studs), bevels 0.03 to 0.12 studs, tilt 1 to 3 degrees, seeded random (stall example). One grid per voxel model; three tones per material.
- **Gotchas:** Mixed pivot rules across pieces; hand-typed awning angle (use two anchor points).
- **Sources:** Modular Environment Kits; Bevels Chamfers and Edge Highlights; Stylised Shop Stand Worked Example; Textures Decals and Texture Memory.

8. Market stalls, hub stations, fire/glow
- **Facts:** Stall example: posts 7.6 studs front, 9.0 back, awning slopes to front, 8 stripes, sag 0.12 studs. Lantern: emissive glass plus a warm PointLight. Stations: ProximityPrompt RequiresLineOfSight true by default; decor blocks it; keep prompts 20+ studs apart at 10-stud range (rule of thumb); no floor pads; 46-stud keep-clear radius; approach cone 30 degrees to 30 studs. Neon is not light; LightEmission is additive, not lighting. Light Range max 120. Lights: 8 to 12 visible, 2 to 3 shadowed on phone (rule of thumb); disable not delete. Particles: rate cap 400/s per emitter (100 mobile); 16 emitters per kit folder; set LightInfluence 0 explicitly; pool emitters. Fire recipe, forge: not in vault.
- **Gotchas:** Decor light with Shadows on casts self-shadow from its shade; VFX lights must expire.
- **Sources:** Stylised Shop Stand Worked Example; Lobby and Hub Design; Light Sources and Shadows; Particle Emitters In Depth.

Most worth reading in full:
1. Mesh Optimization for Mobile
2. Art Budgets - Triangles Draw Calls Memory
3. Exporting and Validating Models for Roblox
4. Voxel Art - Studs Outlines and Style Kits
5. Stylised Shop Stand Worked Example
6. Lobby and Hub Design

API check (vault snapshot): current: MeshPart.RenderFidelity, MeshPart.DoubleSided, BasePart.CastShadow, BasePart.CanQuery, BasePart.CanTouch, Highlight, ParticleEmitter.LightInfluence, Light.Shadows, SurfaceAppearance.AlphaMode, SurfaceAppearance.ColorMap, AssetService.CreateMeshPartAsync, Lighting.GlobalShadows. Not in snapshot (name unverified there, not confirmed wrong): MeshPart.CollisionFidelity, Light.Range, Workspace.MeshStreamingAndImprovedLoDs, Material.Neon.