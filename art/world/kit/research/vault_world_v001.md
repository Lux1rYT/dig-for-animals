LihFolk vault report: Blender vs Studio for the round hub world. Vault path used: C:/Users/Bruh/.claude/plugins/cache/lihfolk/lihfolk/2.5.0/LihFolk Vault V2 (no VAULT= line given). Method: vault.py search and section reads, not a full INDEX.md walk. Nothing was written.

1. When Blender meshes vs Studio parts/terrain
- Parts: structure, collision, blockouts, walls and floors. Cheapest exact collision; fastest to iterate. Sources: "Parts Unions and MeshParts" (decision table, rule of thumb).
- Terrain: ground, hills, cliffs, caves; its own renderer; 4x4x4-stud voxels, resolution 4. Sources: "Parts Unions and MeshParts", "Terrain - Engine Reference Card" (Docs).
- MeshParts: organic, detailed, textured or repeated shapes; cheap per triangle and instance when they match. Rule: Parts for structure, MeshParts for looks, Terrain for ground, unions rarely. Source: "Parts Unions and MeshParts".
- Repeated props: one mesh, cloned. Unions are wrong for repeats and curves. Source: "Parts Unions and MeshParts".
- Gotcha: keep detailed meshes non-colliding with invisible Part colliders. Source: "Collision and Physics Geometry", "Exporting and Validating Models for Roblox".

2. Modular kit method (source: "Modular Environment Kits")
- Pick one grid first. 4 studs suits most buildings; 16-60 suits terrain-scale pieces. Write down grid, wall height, thickness, door size.
- One pivot rule per kit, on the ground, facing -Y in Blender.
- Piece list example: about 12-15 unique pieces, plus 3 variants of the straight wall.
- Contact faces flat, no bevels on joins; hide seams with pillars and trims.
- Assembly: whole kit exported as one file or Package, or pieces placed by script (seeded, recorded). Hand placement in Studio uses move snap to the kit grid.
- Validate with the grid check script before export.

3. Limits and costs (sources: "Exporting and Validating Models for Roblox", "Modeling in Blender for Roblox", "Mesh Optimization for Mobile", "Level of Detail and Model Streaming", "Art Budgets - Triangles Draw Calls Memory")
- 20,000 triangles per mesh (Docs). Over that fails import; split or decimate.
- 1 material per mesh and 1 UV set in 0..1 (Docs). Multi-slot objects import as several MeshParts.
- Phone budgets (rule of thumb): small repeated prop 100-800 tris; medium prop/stall 800-3,000; hero 5,000-10,000; gate 6,000-12,000; visible scene 300k-600k.
- Collision: Box, Hull, Default, PreciseConvexDecomposition. CollisionFidelity cannot change on a loaded part (Measured). Use AssetService:CreateMeshPartAsync. The API snapshot did not confirm MeshPart.CollisionFidelity.
- Textures: 512 for most, 1024 for large surfaces (Docs). 1024 costs 4x the memory of 512. Memory scales with pixels, not file size.
- Streaming: Workspace.StreamingEnabled; StreamingTargetRadius default 1024; StreamingMinRadius default 64. Model.ModelStreamingMode Atomic for stalls and stations. Persistent used sparingly. A 570-stud hub fits inside 1024 (inference).
- RenderFidelity Automatic: Highest under 250 studs, Medium to 500, Lowest beyond (Docs). Caveat: Workspace.MeshStreamingAndImprovedLoDs ignores RenderFidelity (Docs, per vault; not in API snapshot).
- Draw calls: identical MeshContent plus identical SurfaceAppearance instance. Re-importing creates new IDs and breaks instancing (Docs). Decals and Textures batch poorly.
- Merge: merge unique detail per object; keep repeats separate. Split large world pieces into 50-150-stud chunks for culling (rule of thumb).

4. Repeating patterns (sources: "Textures Decals and Texture Memory", "Voxel Art - Studs Outlines and Style Kits", "Materials MaterialVariants and SurfaceAppearance", "UV Unwrapping", "Modeling in Blender for Roblox")
- Parts: a Texture object with a mostly transparent stud image, StudsPerTileU/V = 8, on up-facing faces only (the production hub used a 4x4-stud image per 8-stud tile). Walls and props stay smooth.
- Meshes: SurfaceAppearance with AlphaMode Overlay, or a stud normal map with white ColorMap (recommended). Colour from Color, so one map serves all colours.
- Geometry studs cost about 20 triangles per stud face: never in game meshes.
- Texel density: keep consistent per kit (Roblox anchor: 256 px for 5-stud, 512 for 10, 1024 for 20).
- Seams: one UV map; use a trim sheet with padding; avoid stretch.
- Checker-specific rule: not in vault; the stud rules above apply.

5. Import pipeline (sources: "Modeling in Blender for Roblox", "Blender Workflow for Roblox Creators", "Exporting FBX vs GLB", "Exporting and Validating Models for Roblox", "Modular Environment Kits")
- Units: 1 Blender unit = 1 stud; apply all transforms.
- Scale: FBX Unit Scale only (others 1.0), or GLB with no scale fix. Use one method. GLB: Apply Modifiers on (keeps Armature).
- Origins: bottom centre for props; Use Imported Pivot on; keep scene positions to reproduce a layout.
- Bulk: upload a kit as one Package (production hub: 149-150 MeshParts). The upload add-on can silently fail on token revocation or poll timeouts.
- Swap blockouts to art with dry-run (production: 339 cliff and 677 tree blockouts). Keep blockout parts as invisible colliders.

6. Vault advice for this world (my synthesis from items above)
- Blender: stalls (one mesh each, cloned, shared atlas), fence pieces as a kit, tower as hero (split if over 20k), ring gallery and biome-band wall modules (curved rings, 6-16 profile points by distance; split into chunks; a 128-stud band is a natural chunk, inference). Curved modules: "Curve-Based Modelling in Blender for Roblox".
- Studio: hub ground and pit mass as Terrain (or a Part with a stud Texture). Blockout the whole world in Parts first.
- Grid: 128 and 96 are multiples of 4; 570 is not (570/4 = 142.5). Choose 568 or 572, or accept a partial module. Source: "Voxel Scale Grids and Stud Alignment" (4-stud module with terrain).
- Order: (a) lock grid and budgets in a spec; (b) playtest the blockout on phone ("Level Design for Roblox"); (c) build one band module and one stall, validate, device-test; (d) import kit as Package; (e) blockout swap, dry-run first; (f) stud texture pass; (g) streaming and LOD audit.

Gotchas: FBX scale stacking causes 100x errors. A palette TextureID blocks Material changes (Measured).

Read these in full: "Modular Environment Kits"; "Modeling in Blender for Roblox"; "Mesh Optimization for Mobile"; "Parts Unions and MeshParts"; "Level of Detail and Model Streaming"; "Voxel Art - Studs Outlines and Style Kits".

Sources: vault notes named above; Roblox limits are Docs per the vault; measurements are Measured per the vault; numbers from the vault's rules of thumb are labelled rule of thumb.