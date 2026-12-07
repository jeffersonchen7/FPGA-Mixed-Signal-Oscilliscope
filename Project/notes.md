# Mixed-Signal Analyzer: Khalil's part (M1, M2, final) + the integrated build

Covers Khalil's column for every week: week 8 reading, Milestone 1 (ADC controller, 2K×12 buffer, free-running trace), Milestone 2 (trigger, analog controls, PWM DAC) and the final milestone (numbered axes and the trigger position on screen; calibration was taken out). The final build, `analyzer.qpf`, also runs the partner's logic analyzer on the same board and screen.

## Week 8 reading notes

### The ADC chip
The board's ADC is an **LTC2308**: 12-bit, 500 kSPS, 0–4.096 V, so 1 LSB = 1 mV. It sits on the FPGA pins `ADC_CS_N` (wired to the LTC2308's CONVST), `ADC_SCLK`, `ADC_DIN` and `ADC_DOUT`. `analog_core.v` and `tests/adc_test/adc_test.v` both use `adc_ltc2308`.

### LTC2308 (`adc_ltc2308.v`)
- One conversion every 125 clocks: **400 kSPS**.
- A 40 ns CONVST pulse starts the conversion, which takes up to 1.6 µs. Reading starts 1.68 µs in.
- 12 SCK pulses at 25 MHz, with SDO sampled just before each SCK falling edge.
- The SDI config word `100010` (single-ended CH0, unipolar) goes out on the first 6 SCK rising edges.

## Milestone 1 build (`analog_scope.v`)
- **Signal path:** the ADC feeds the 2048×12 RAM (`analog_capture.v` + `analog_ram.v`), which feeds a VGA trace drawn as the beam scans (`vga_sync.v`, called `vga_timing.v` until the final milestone, + `analog_trace.v`).
- **Buffer:** the RAM is used as two 1024-sample halves. One fills with 640 new samples while the other is displayed, and they swap during vertical blanking. That makes it free-running, with no trigger.
- **Trace area:** the bottom 256 rows (y 224–479), 16 mV per row. One column is one sample (2.5 µs), so the screen spans 1.6 ms. The top 224 rows are left for Jefferson's digital traces.

| Control | Function |
|---|---|
| KEY0 | reset |
| SW0 | 0 = ADC CH0, 1 = internal test triangle (`test_wave.v`), to check buffer + VGA without the ADC |
| SW1 | hold: stop swapping, freezes the picture (checks the buffer keeps its data) |
| HEX2–0 | live sample in hex (LTC2308: hex mV) |

## Standalone tests (`tests/`)
Each test only needs its own top file plus the module(s) it tests. Each has a Quartus project, a `ModelSim/` testbench, and a `DESim/` build.

| Test | What it checks | On the board |
|---|---|---|
| `adc_test` | ADC controller only | HEX2–0 = sample in hex; HEX5–3 = samples per ms in hex (should be **190** = 400 kSPS); LEDR = bar graph; SW0 = hold. CH0 to GND shows 000, to 3.3 V about CE4, to 5 V FFF. |
| `ram_test` | 2K×12 RAM only | On reset it writes address+0x123 to all 2048 words, then reads them all back. **LEDR0 = pass, LEDR1 = fail**, LEDR9 = done. Then SW9–0 (+ hold KEY1 for the upper half) picks an address: HEX5–3 = address, HEX2–0 = data (should be address+123). |
| `vga_test` | VGA timing + trace drawing only (no ADC, no RAM) | A white border, a line at row 223 (top of the analog area) and a triangle trace in the bottom 256 rows. |

ModelSim results:
- **tb_adc_test:** passes (values, hold, 400 samples/ms).
- **tb_ram_test:** passes. I also broke one RAM address on purpose and the fail LED came on.
- **tb_vga_test:** passes. Line period is 32 µs and frame period 16.8 ms (60 Hz), with 307200 visible pixels. The picture goes to `vga_test.ppm`.

The main `ModelSim/` folder has:
- `tb_adc`: the ADC controller against the LTC2308 chip model.
- `tb_core`: the signal path only (mux, capture, RAM, live register) on the test triangle. It was used for the M1 report.
- `tb_scope`: the full milestone. It writes `frame_adc.ppm` (sine through the ADC) and `frame_test.ppm` (internal triangle).
- Run any of them with `do tb_adc.do`, `do tb_core.do` (or the `.tcl` versions).

## DESim
DESim has no ADC and its screen is 160×120. So:
- `DESim/M1/` (full milestone 1): the ADC controller talks to `ltc2308_model.v`, and `afe_model.v` supplies the signal. **SW9–8** pick it: 00 = 2.5 kHz sine, 01 = 1 kHz square, 10 = triangle, 11 = 1000 mV DC. SW0/SW1 work as on the board. The trace is drawn on rows 56–119 using every 4th sample.
- `tests/adc_test/DESim`: the simulated input voltage is set by **SW9–1 × 16 mV**. For example, SW9–1 = 3 gives 48 mV, shown as 030.
- `tests/ram_test/DESim`: same as the board.
- `tests/vga_test/DESim`: the same test pattern at 160×120.

Run `~/DESim/DESim_kc.sh`, open the folder, Compile, Start Simulation, then click KEY0 once. DESim starts the KEYs at 0 until they are clicked.

## Milestone 2
Khalil's week-10 column: analog level/slope trigger, analog controls (trigger level, ×1/×0.1), PWM DAC. It lives in this same folder as a second Quartus project, `scope_m2.qpf` (top `scope_m2`), which reuses the M1 modules unchanged. `analog_scope.qpf` is still the Milestone 1 build.

- **New files:** `analog_trigger.v`, `trig_capture.v` (replaces `analog_capture.v`), `scope_core.v`, `level_adjust.v`, `pwm_dac.v`, `bin2bcd.v`, `scope_m2.v`.
- **Quartus:** `scope_m2.qpf`. Compiled: `output_files/scope_m2.sof`. 0 errors; 11.4 ns setup slack.
- **ModelSim (`ModelSim/`, shared with M1):** `do tb_trigger.do`, `tb_capture.do`, `tb_pwm.do`, `tb_controls.do`. These are simple tests with no models; you read the results off the waves. `Project.mpf` has every file from both milestones.
- **DESim (`DESim/M2`):** SW8 picks the input. 0 = the sine model, 1 = the DAC through the RC model.

| Control | Function |
|---|---|
| KEY0 / KEY1 | Reset / force a capture |
| KEY3 / KEY2 | Up / down 32 (hold to repeat). Adjusts the trigger level when SW5 = 0, the DAC level when SW5 = 1 |
| SW0 / SW1 | Test triangle / hold |
| SW2 / SW3 | Falling slope / normal mode (off = auto, 40 ms timeout) |
| SW4 | ×0.1 probe: HEX ×10, GPIO_1[33] high |
| SW7–6 | DAC mode: 00 off, 01 DC, 10 1 kHz square, 11 triangle |
| SW9 | HEX shows the live reading (L) instead of t/d |
| LEDR2 / LEDR3 / LEDR9 | Armed / last capture was a real trigger / PWM glow |
| GPIO_1[35] (JP2 pin 40) | PWM out. Use 1 kΩ + 100 nF to GND, then wire to ADC_IN0 for the self-test loop |

## Final milestone + integration (`analyzer.qpf`, top `analyzer`)
My scope gets numbered axes and an on-screen trigger position, and runs next to the partner's logic analyzer on one board and one VGA screen. Calibration was removed. Compiled: `output_files/analyzer.sof`, timing met (about 6.7 ns slack), 2 % of the logic.

- **Mine:** `scope_final.v` (my final top level; also builds on its own as `scope_final.qpf`, with exactly the M2 switches), `axes.v` (grid, axis lines, voltage and time numbers, the `T x.xxxV` tag on the trigger line), `font_rom.v`. Everything else is the M1/M2 files, unchanged. `measure.v` (MAX/MIN/AVG readouts) is built and tested (`do tb_measure.do`) but not on screen.
- **Partner's:** `partner/logic_analyzer.v` and `partner/vga_display.v`, exactly as sent. Their test: `do tb_logic_analyzer.do` (prints ALL TESTS PASSED).
- **Joining the two:** only `analyzer.v`. My `vga_timing` module was renamed `vga_sync` because the partner's file has its own `vga_timing`.
- **ModelSim:** M1/M2 tests as before, `do tb_measure.do`, `do tb_logic_analyzer.do`, and `do tb_frame.do` (draws two whole frames of the integrated build to `g_main.ppm` / `g_probe.ppm`).

### Wiring
- **Analog input:** your 0–4 V signal on ADC_IN0, plus GND.
- **DAC (optional):** GPIO_1[35] (JP2 pin 40) → 1 kΩ → node, 100 nF from the node to GND; run the node to ADC_IN0 to see it on screen.
- **Digital probes:** GPIO_0[7:0] (JP1 pins 1–8), 3.3 V logic only, plus GND. For a quick self-test, jumper JP2 pins 1–8 (the partner's test signals) to JP1 pins 1–8.

### Controls (full layout: `switch_layout.html`)
SW9 picks whose switches SW7–0 are. A setting only changes when its switch is **flipped** while it belongs to that side. KEY0 resets both.

| SW9 SW8 | Whose | Switches | Keys | LEDs |
|---|---|---|---|---|
| down, any | mine | SW0 test triangle, SW1 hold, SW2 falling, SW3 normal (off = auto), SW4 ×0.1 probe, SW5 keys adjust DAC (off = trigger level), SW7–6 DAC mode | KEY3/2 level ±32 mV, KEY1 force | LEDR0 test, 1 hold, 2 waiting, 3 triggered, 4 probe, 5 SW5, 9 PWM |
| up, down | partner's SW7–0 | SW1–0 zoom, SW6–2 pan (×128 samples), SW7 live | KEY1 one capture (live off) | LEDR1–0 state, 8 busy, 9 done |
| up, up | partner's SW9–8 | SW0 = their SW8 (10 MSPS), SW1 = their SW9 (test signals) | KEY1 one capture | same |

HEX always shows mine: `t` + trigger level or `d` + DAC level, in mV.

### Screen
- **Rows 0–287:** the partner's display (8 lanes + their time axis).
- **Rows 294–469:** my analog plot, 0–4 V (0–40 V with the probe), 0.5 V grid, trigger level as a dashed line with its `T` tag, trigger position as a dotted line at 0 µs.
- **Row 59 (472–479):** my time axis, −800 … +640 µs from the trigger.
