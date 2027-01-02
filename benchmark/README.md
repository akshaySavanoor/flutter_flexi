# Measuring layout and memory

Run from the repository root with the stable Flutter SDK. Close other builds and run several times on the same host before comparing branches.

```sh
flutter pub get
flutter test --no-pub --enable-vmservice -r expanded benchmark/layout_test.dart
```

The test prints one JSON object. Save the output outside the package if you need a local history.

| Field | Interpretation |
| --- | --- |
| `initialTiles` | Tile builds on first layout of 10,000 items in a 360 × 500 viewport, including the scroll cache |
| `resize` | Median and 95th percentile elapsed microseconds per widget pump as width changes from 360 to 778 |
| `scroll` | Same measurements for 180 logical pixel scroll jumps |
| `mounted` | Live reference counts, Dart heap and process memory while the grid is attached |
| `postGc` | The same counts after 10, 20, 30 and 40 mount and removal cycles, with collection requested before every sample |

Each timing series excludes ten warmup pumps and measures 60 samples. Timings include test framework work. Compare like-for-like runs. Device rendering also depends on rasterization, refresh rate and hardware.

The test requires the grid and configuration instances to be visible to the VM while mounted. It checks that their counts return to zero after removal and that the scroll controller detaches. Heap and resident set size include unrelated allocations, caches and profiler overhead. Investigate sustained growth with allocation snapshots even if the tracked counts pass.

## Check a device

1. In `example`, run `flutter run --profile` on the target device and turn off the debug overlay in settings.
2. Open DevTools Performance, warm the app and record a repeatable sequence of scrolling, resizing and switching screens. Inspect build and raster times separately.
3. In Memory, collect garbage and take a snapshot. Repeat the sequence, return to the same screen, collect again and compare retained objects and retaining paths.
4. Record the device, Flutter version, build mode, text scale, refresh rate and actions with the results.
