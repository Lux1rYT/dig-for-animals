Vault: C:/Users/Bruh/.claude/plugins/cache/lihfolk/lihfolk/2.5.0/LihFolk Vault V2 (VAULT line not in prompt; fallback path used). Python works. Vault is read-only here; nothing edited. Blender/Studio not touched.

**1. Rebirth/prestige must communicate**
- Resets: soft currency (cash/coins), most gates, optionally soft-currency upgrades. Keeps: rebirth count and multiplier, collection/index, cosmetics, weapons, fast travel to furthest region, quest/achievement progress. Source: "Progression and Pacing Design" §5 (What a rebirth should keep); "Rebirth and Prestige System End to End" §1.
- Multiplier/tiers: rebirth adds, prestige multiplies: `(1 + 0.5*rebirths) * (1 + 1.0*prestige)`, prestige at 25 rebirths (rule of thumb). Cost `R0*g^k`; multiplier should grow slower than cost (1.5^k vs g=2). Same sources.
- Show now-vs-after with a red "RESETS" tag before confirming. Source: "Genre Playbook - Simulators" §7.
- Place type (shrine/portal/statue/machine/altar): not in vault. Vault only gives a server-visible celebratory effect (gold rings, light pillar, burst) as the moment.
- Fails: linear multiplier vs exponential cost; reset feels like punishment when the long goal is collection or story; rebirth gate arriving before players understand it reads as a wall. Sources: "Progression and Pacing Design" §5; "Genre Playbook - Simulators" §7.

**2. Hub landmark rules**
- One global landmark per district. Silhouette must be unique (test as pure black against sky). Source: "Level Design Principles - Flow Sightlines and Landmarks" §4.
- Size: hero at least 1.5x taller than anything else in its zone (Rule of thumb). Landmark should cover 3-5 degrees from where needed; under ~2 degrees is a speck on phone (Measured/derived from 70 deg FOV, Docs). Source: same note §3; "World Composition and Set Dressing - Designed, Not Scattered" §2.
- Focal order: hero, primary, secondary, tertiary. Light the objective, not decoration. Keep-clear radius around each station: 46 studs (reference hub, measured). Source: "World Composition and Set Dressing..." §2-3.
- First frame after respawn should contain a global landmark. Source: "Level Design Principles..." §4.
- Interactable: ProximityPrompt works on BasePart, Attachment, or Model with PrimaryPart. RequiresLineOfSight default true. ActionText/ObjectText localised. Source: "ProximityPrompt - Engine Reference Card" Limits.

**3. Hooks**
- Prompt: a rebirth is destructive, so use HoldDuration; server checks distance, state and cooldown. Source: "ProximityPrompt - Engine Reference Card"; "Clickable and Interactive Parts".
- Remap GamepadKeyCode off ButtonX if an ability uses it. Source: "ProximityPrompt Gamepad Keys and the Hidden PlayerList Tab".
- Counter/tier display: numeric leaderstat first. Next-goal "Rebirth now" shown at gates. Source: "Rebirth and Prestige System End to End" §12; "Genre Playbook" §7.
- Effects/sound: play feedback sounds on clients; preload; pool effects. Source: "Sound Fundamentals"; "Juice on a Budget - Mobile and Low-End".
- Growing with count: vault only gives rebirth tokens/shop and new multiplier sources. Visual growth by count: not in vault.

**4. Cautions**
- Never put Robux rewards in a reset list; confirm both resets. Source: "Rebirth and Prestige System End to End" §10.
- Avoid pain-to-pay friction and pop-up ambushes. Source: "Ethical Design and Player Trust" §3.
- Accessibility: honour GuiService preferences; test at Largest text size; body contrast at least 4.5:1; reduced-motion setting for shake/flash. Source: "Accessibility"; "Screen Damage Effects" §3.
- Mobile: set LightInfluence 0 explicitly; cap streams; use pools and a per-second particle governor; substitute smaller opaque effects on low tiers; big transparent overdraw hurts phones. Source: "Particle Emitters In Depth"; "VFX Performance Budgets and Culling" §3; "Juice on a Budget" §2.

**5. Theming**
- Vault has no digging/fossil theme note. Use: round or square shape language chosen per asset, one focal feature, exaggerated proportions. Source: "Low-Poly and Stylized Modeling" §3.
- Standing out via theme and a strong identity in the icon and first 30 seconds. Source: "Genre Playbook - Simulators" §9.

**5 landmark directions (my proposals applying the rules above; not from the vault)**
1. Burrow shaft: one tall round stud-brick shaft rising from pit centre, at least 1.5x taller than stalls; prompt at base with HoldDuration.
2. Fossil-rib arch: bone arch framing the pit-rim gate, unique silhouette, seen from spawn; prompt on its PrimaryPart.
3. Egg nest on plinth: egg cracks through stages by rebirth count; the stage swap is a design choice, not vault-sourced.
4. Giant shovel in stone: shovel driven into the pit rim, dark silhouette, single hold-to-rebirth prompt.
5. Deeper ring: low ring of stud bricks around the pit whose lit segments count tiers; keep glow opaque and small for phones.

Sources: "Progression and Pacing Design"; "Rebirth and Prestige System End to End"; "Genre Playbook - Simulators"; "Level Design Principles - Flow Sightlines and Landmarks"; "World Composition and Set Dressing - Designed, Not Scattered"; "ProximityPrompt - Engine Reference Card"; "Ethical Design and Player Trust"; "Accessibility"; "Particle Emitters In Depth"; "VFX Performance Budgets and Culling"; "Juice on a Budget - Mobile and Low-End"; "Low-Poly and Stylized Modeling".

API check: ModelStreamingMode.Persistent (cited in the sightline note) is not in the API snapshot; unverified.