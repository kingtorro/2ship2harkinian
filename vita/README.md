# 2Ship2Harkinian PS Vita Port

This directory contains the PS Vita port of 2Ship2Harkinian (Majora's Mask).

## Prerequisites

1. **PS Vita with HENkaku**: Your PS Vita must be running HENkaku (homebrew enabler)
2. **Vita SDK**: Install the Vita SDK on your development machine
   - Follow instructions at: https://vitasdk.org/
3. **Game ROM**: You need a legal copy of Majora's Mask ROM

## Building

### Linux/macOS/WSL

1. Set up Vita SDK environment:
   ```bash
   export VITASDK=/path/to/vitasdk
   export PATH=$VITASDK/bin:$PATH
   ```

2. Run the build script:
   ```bash
   cd vita
   ./build.sh
   ```

### Manual Build

1. Create build directory:
   ```bash
   mkdir build-vita && cd build-vita
   ```

2. Configure with CMake:
   ```bash
   cmake .. -DCMAKE_TOOLCHAIN_FILE=../cmake/vita-toolchain.cmake \
            -DCMAKE_BUILD_TYPE=Release \
            -DVITA=ON
   ```

3. Build:
   ```bash
   make -j$(nproc)
   ```

4. Create VPK:
   ```bash
   make vpk
   ```

## Installation

1. Transfer `2ship2harkinian.vpk` to your PS Vita (via FTP, USB, or QR code)
2. Open VitaShell on your PS Vita
3. Navigate to the VPK file
4. Press X to install
5. The game will appear on your home screen

## Controls

| PS Vita | N64 Controller |
|---------|---------------|
| Left Analog | Control Stick |
| D-Pad | D-Pad |
| Cross (X) | A Button |
| Circle (O) | B Button |
| Square | X Button |
| Triangle | Y Button |
| L | L Trigger |
| R | R Trigger |
| Start | Start |
| Select | Z Trigger |
| Right Analog | C Buttons |
| Touch Screen | Menu Navigation |

## Performance

- Target: 30 FPS (may vary in demanding areas)
- Resolution: 960x544 (native PS Vita resolution)
- Anti-aliasing: 4x MSAA

## Memory Usage

The port uses PS Vita's extended memory mode for optimal performance:
- Main Memory: ~256MB
- VRAM: ~128MB
- Texture compression enabled to reduce VRAM usage

## Known Issues

- Some visual effects may be simplified for performance
- Loading times may be longer than on more powerful platforms
- Audio may have slight delays in crowded scenes

## Troubleshooting

### Black Screen on Launch
- Ensure you have the correct ROM file
- Check that all game assets are properly extracted

### Crashes
- Try reinstalling the VPK
- Ensure your PS Vita has the latest HENkaku version
- Check available storage space

### Poor Performance
- Close other applications
- Restart your PS Vita
- Lower graphics settings in game menu (if available)

## Credits

- Original 2Ship2Harkinian team
- Vita SDK developers
- vitaGL for OpenGL ES support
- PS Vita homebrew community