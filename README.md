# AR3NA Circuit for NES

Open **Circuit.MST** in NESmaker 4.5.9. The original AR3NA.MST is preserved. Use the Circuit file for this edition.

## Play

Select toggles Normal and Expert on the title screen. Press Start to begin, pause or resume. Move with the D-pad and hold A to fire in the direction you face. Use B for a limited pulse that clears enemy shots and hits nearby opponents. An extra charge arrives in ring 9. The fourth ring of each zone has a warden. Finish all 16 to see your perfect-ring count. If you lose, Start retries the current ring and Select goes back to the title screen. Progress lasts for the current session.

## Editing

Circuit uses a custom ASM6 base script with the original project’s character and background graphics. The old Overworld map does not define this edition’s levels. Edit the ring names, walls, starting positions and interface text in Routines/AR3NA/layout.py. Run it from that folder to regenerate Rings.asm and check reachability. Run detail.py there to rebuild Pattern.asm after changing the additional tiles. Game rules, movement, sound and drawing live in ArenaCircuitV1.asm.

NESmaker expects the project BMP files in its GraphicAssets/Ar3na folder. The workstation links that folder to the BMP directory here. Copy the three files ending in .asm from Routines/AR3NA to GameEngineData/Routines/AR3NA under NESmaker after editing them. The Circuit project and GameData/CodeTargets.asm both use the new SCR_BASE. Keep exports from the original prototype separate.

## Verification build

From the repository root, with NESmaker's asm6.exe available on the command path, run the following command.

    asm6.exe Routines\AR3NA\ArenaCircuitV1.asm Circuit.nes

The NTSC build uses mapper 0 with 16 KiB PRG and 8 KiB CHR. It should be 24,592 bytes including the iNES header. The release was also assembled through MainASM.asm in a separate copy of NESmaker's GameEngineData with this project's exported files and routines applied. Both outputs matched.

Check title selection, diagonal movement against walls, pause, pulse use, loss, retry and the victory screen. Both modes were cleared with controller input in JSNES.

## Drunk Kitty Studio color edition

This build gives each zone its own hardware palettes, patterned floor, rails and four-tile bumpers. The title card uses a four-by-four tile studio emblem. The original collision map, enemy behavior, firing, controls, pulse charges and difficulty settings are preserved.

The art generator is in Routines/AR3NA/arena_art.py. Run layout.py and detail.py from that directory after editing the patterns or palettes. The first generates the 16 tile lists and PPU attribute tables from the collision grids. The second fills the 96 reserved background tiles. The NESmaker base script still targets NROM-128. No extra mapper or CHR bank is required.

[Play the game](https://www.drunkyetistudio.com/roms/play-nes/) or [download the cartridge](https://www.drunkyetistudio.com/roms/ar3na-circuit.nes). [Sharing terms](https://www.drunkyetistudio.com/roms/play-nes/terms.txt) cover the unchanged ROM only. Copyright is retained. No resale.
