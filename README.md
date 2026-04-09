# RoomEQ

Acoustic room analyzer for iOS. Measure reverb, frequency response, and problem areas, then get specific treatment recommendations.

## Why

Home studio sounds muddy? Podcast room too echoey? RoomEQ tells you exactly what's wrong and how to fix it — without hiring a $200/hour acoustician.

## Privacy

- **No network permissions.** No analytics. No telemetry.
- **No account required.** No cloud sync.
- **All data stays on your device.**
- **Open source.** Audit the code yourself.

## Features

- Sweep tone analysis (20Hz-20kHz logarithmic sine sweep)
- Impulse analysis (clap detection for quick RT60)
- RT60 measurement per octave band
- Frequency response visualization with target curve overlay
- A-F room grading based on room type targets
- Plain English diagnosis with pro data underneath
- Treatment recommendations with materials and placement
- Room profiles with measurement history
- Before/after comparison with overlaid charts
- PDF acoustic analysis reports
- Supports: studios, podcast booths, home theaters, rehearsal spaces

## Requirements

- iOS 17.0+
- Xcode 16+

## Building

1. Clone the repo
2. Open `RoomEQ.xcodeproj` in Xcode
3. Build and run on simulator or device

## License

MIT -- see [LICENSE](LICENSE)
