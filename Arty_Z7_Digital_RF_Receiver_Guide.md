# Arty Z7-20 Digital RF Receiver

## 1. Purpose and scope

**VHDL design and simulation guide · 2 December 2026**

The receiver accepts a signed 12-bit ADC sample on every rising clock edge. It shifts a tone near the oscillator frequency down toward zero frequency, filters it, and emits one signed 24-bit I/Q pair for every two input samples. A downstream block can read each new pair when `out_valid` is high.

Open [digital_rf_receiver.xpr](digital_rf_receiver.xpr) in Vivado. The project was saved with Vivado 2026.1 for the Digilent Arty Z7-20 (`xc7z020clg400-1`). The design top is `mixer_decimated_top` and the default simulation top is `decimated_top_sim`.

The FPGA implements a digital downconverter. Its input is an ADC sample that has already been digitized. Its output is the filtered in-phase and quadrature data that a downstream block can use to measure amplitude and phase.

## 2. The complete data path

```text
                     four-phase NCO
                         cos, sin
                             |
signed ADC sample -------> mixer
                         /       \
                      I FIR     Q FIR
                         \       /
                      decimator by 2
                             |
                    i_out, q_out, out_valid
```

The signal splits into two paths at the mixer. Both paths have their own filter history. The decimator captures them together, preserving the relationship between I and Q.

## 3. Project organization

The [mixer top](digital_rf_receiver.srcs/sources_1/new/mixer_top.vhd) connects the reference oscillator to the mixer. The [filtered top](digital_rf_receiver.srcs/sources_1/new/mixer_filtered_top.vhd) adds the two FIRs. The [receiver top](digital_rf_receiver.srcs/sources_1/new/mixer_decimated_top.vhd) connects the filtered channels to the decimator.

Open the .xpr file to load the saved source sets. The receiver VHDL lives under `digital_rf_receiver.srcs/sources_1/new`. Each wrapper exposes the result of one more processing stage, so you can simulate the raw mixer, the filtered pair, or the complete receiver.

## 4. Top-level interface

| Port | Type | Meaning |
| --- | --- | --- |
| `clk` | 1-bit input | Shared rising-edge sample clock for all stages. |
| `rst` | 1-bit input | Active-high synchronous reset. Assert across a rising edge to reset the phase, FIR histories and outputs, and decimator state and outputs. |
| `adc_sample` | Signed 12-bit input | Two’s-complement value from −2048 to +2047. Supply a sample before each rising edge. A held value is sampled again. |
| `i_out`, `q_out` | Two signed 24-bit outputs | Filtered and decimated pair. Both outputs hold their last values between captures. |
| `out_valid` | 1-bit output | High for one clock period per captured pair. Two consecutive valid pairs can have identical values. |

## 5. VHDL modules and arithmetic

| Stage | What happens on a rising edge |
| --- | --- |
| [NCO](digital_rf_receiver.srcs/sources_1/new/NCO.vhd) | Reset selects phase 0. With reset released, the phase advances through four positions. The lookup tables supply cosine and sine pairs (1,0), (0,1), (−1,0), (0,−1). One turn takes four samples. |
| [Mixer](digital_rf_receiver.srcs/sources_1/new/mixer.vhd) | Registers I = sample × cosine and Q = −(sample × sine), using the phase present just before the edge. For input 8 at phase 1, I = 0 and Q = −8. Each signed 12-by-12 multiplication gives a 24-bit product. The Q sign change happens at the full product width. |
| [FIR](digital_rf_receiver.srcs/sources_1/new/FIR.vhd), one per channel | Averages the current mixer value and the saved previous value on that channel. The 25-bit signed sum handles both extremes of two 24-bit inputs. An arithmetic right shift divides by two, rounding downward. A sum of −3 gives −2. |
| [Decimator](digital_rf_receiver.srcs/sources_1/new/decimator.vhd) | Captures the two FIR outputs together on the first edge after reset release and every other edge thereafter. On intervening edges it holds both output values and clears `out_valid`. |

### Why a tone becomes a steady pair

The mixer multiplies the real input by cosine and negative sine. A tone at the reference frequency produces a constant component plus a component at twice the reference frequency. Here the reference is one quarter of the sample rate, so that second component alternates sign every sample. Averaging two successive values cancels the alternating component while preserving the constant one. The resulting I/Q pair describes the tone relative to the oscillator.

A nearby tone leaves a slowly rotating I/Q pair whose rotation frequency is the signed difference between the input and reference frequencies. The two-tap FIR has limited rejection away from its exact cancellation frequency. As a result, other components can survive filtering and fold into the output band during decimation.

## 6. Reset, pipeline timing and output validity

Every stage reads the values already present at its inputs when the edge arrives. A product registered by the mixer on one edge reaches the FIR output on the next edge. The decimator can capture it one edge later if that edge is selected. The mixer continues sampling during reset. The default bench drives zero during reset, giving the example below a known starting state.

The decimator toggles its internal variable before testing it. Reset sets that variable to zero, so the first active edge selects a pair. The data registers hold their values on skipped edges. A high valid flag means a pair was captured, even when that pair is zero or equals the preceding pair.

## 7. Worked example from ADC input to I/Q

The bench repeats 8, 8, −8, −8 twice. Index 0 is the first rising edge after reset release. The phase column shows the phase used at that edge. The three output columns show register values after the edge.

| Index | ADC | Phase | Raw mixer (I,Q) | FIR (I,Q) | Receiver (I,Q) | out_valid |
| ---: | ---: | ---: | --- | --- | --- | ---: |
| 0 | 8 | 0 | (8, 0) | (0, 0) | (0, 0) | 1 |
| 1 | 8 | 1 | (0, −8) | (4, 0) | (0, 0) | 0 |
| 2 | −8 | 2 | (8, 0) | (4, −4) | (4, 0) | 1 |
| 3 | −8 | 3 | (0, −8) | (4, −4) | (4, 0) | 0 |
| 4 | 8 | 0 | (8, 0) | (4, −4) | (4, −4) | 1 |
| 5 | 8 | 1 | (0, −8) | (4, −4) | (4, −4) | 0 |
| 6 | −8 | 2 | (8, 0) | (4, −4) | (4, −4) | 1 |
| 7 | −8 | 3 | (0, −8) | (4, −4) | (4, −4) | 0 |

At index 2, the FIR averages the mixer results from indices 0 and 1. I becomes (8 + 0)/2 = 4 and Q becomes (0 − 8)/2 = −4. On that same edge the decimator captures the FIR’s earlier pair (4, 0). This explains both the startup values and the apparent delay in the waveform. The four valid rows match the project’s [saved XSim log](digital_rf_receiver.sim/sim_1/behav/xsim/simulate.log).

The steady pair (4, −4) has magnitude √(4² + (−4)²) ≈ 5.66 and phase atan2(−4, 4) = −45° relative to the reference. These are the magnitude and phase of the filtered baseband pair. For a matched real sinusoid and this unit-amplitude reference, the baseband magnitude is half the input sinusoid’s peak amplitude, before rounding.

## 8. Run the receiver in Vivado

1. Open the project. Under **Simulation Sources → sim_1**, select [decimated_top_sim](digital_rf_receiver.srcs/sim_1/new/decimated_top_sim.v) as the simulation top.
2. Choose **Run Simulation → Run Behavioral Simulation** and run until the testbench calls `$finish`.
3. Display `clk`, `rst`, `adc_sample`, `i_out`, `q_out` and `out_valid`. Use **Signed Decimal** for the sample and I/Q buses. To follow the internal path, inspect `sample_i` and `sample_q` inside `uut/u1` for the mixer outputs and `i` and `q` inside `uut` for the FIR outputs.
4. Compare the printed pairs with the valid rows in section 7. The bench sets input samples on falling edges, then reads the registered outputs 1 ns after rising edges. Its console label `expected` prints the observed output. The bench relies on you to compare those values.

## 9. Verification and evidence

Select a bench under **Simulation Sources**, choose **Set as Top**, and launch behavioral simulation. Restore `decimated_top_sim` for the full receiver.

| Bench | What to observe |
| --- | --- |
| [NCO_sim](digital_rf_receiver.srcs/sim_1/new/NCO_sim.v) | Four phases, wraparound and return to phase 0 on reset. |
| [mixer_sim](digital_rf_receiver.srcs/sim_1/new/mixer_sim.v) | Signed products, including Q = −4,194,304 when both the ADC and sine inputs are −2048. |
| [mixer_top_sim](digital_rf_receiver.srcs/sim_1/imports/new/mixer_top_sim.v) | One complete turn with ADC input 1. The project uses the testbench copy in `sim_1/imports/new`. |
| [FIR_sim](digital_rf_receiver.srcs/sim_1/new/FIR_sim.v) | Inputs 8, 0, 6, −9 produce outputs 4, 4, 3, −2 after reset. |
| [top_filtered_sim](digital_rf_receiver.srcs/sim_1/new/top_filtered_sim.v) | The cycle delay and I/Q values between mixing and filtering. |
| [decimator_sim](digital_rf_receiver.srcs/sim_1/new/decimator_sim.v) | Inputs (1,1) through (4,4) produce valid outputs (1,1) and (3,3). |

The saved full-chain XSim run printed valid pairs at input indices 0, 2, 4 and 6 and finished at 97 ns. The console provides the four output observations. The intermediate mixer and FIR columns in section 7 are calculated from the VHDL and can be checked in the waveform.

## 10. Clock rates and performance

| Configuration | Clock period | Input sample rate | Mixer reference | Valid output rate |
| --- | ---: | ---: | ---: | ---: |
| Saved receiver bench | 10 ns | 100 MS/s | 25 MHz | 50 million I/Q pairs/s |
| Receiver driven at 125 MHz | 8 ns | 125 MS/s | 31.25 MHz | 62.5 million I/Q pairs/s |

The saved receiver testbench toggles its clock every 5 ns. A 125 MHz clock toggles every 4 ns. The worked example is indexed by rising edges, so its numerical results apply at either rate. The active receiver uses the external clock directly. Its saved constraints set is empty, so board timing at 125 MHz remains unverified.

## 11. Troubleshooting

| Waveform or console observation | What to check |
| --- | --- |
| A negative sample appears as a large positive number | Select signed decimal for the bus. If the bits are wrong too, check the stimulus width. A narrow unsigned value can acquire leading zeros when copied into a wider bus. |
| I/Q seems one sample behind | Follow one rising edge through the registered stages. Compare the decimator input before that edge with its output immediately afterward. |
| The first valid pair is (0,0) | With the default stimulus, this is the FIR reset value. The first ADC sample is only entering the mixer on that edge. |
| The settled pair has a different sign | Check which oscillator phase coincided with the first ADC sample and confirm that Q uses the negative sine product. A one-clock input delay changes the reference angle by 90°. |
| Two consecutive reads show the same I/Q numbers | Check the valid flag on each clock. A held output has valid low. A newly captured sample can have the same value with valid high. |

## 12. Learning reference

| Term | Meaning in this receiver |
| --- | --- |
| NCO | Numerically controlled oscillator. This implementation steps through four fixed reference phases per turn. |
| I and Q | Cartesian coordinates of the complex baseband sample. I lies on the cosine axis and Q follows the negative-sine mixing convention. |
| FIR | Finite impulse response. Here each result depends on two successive mixer samples in the same channel. |
| Decimation by two | One output pair is captured for every two input clocks. The two-tap filter acts before this rate change. |
| Pipeline latency | The clock edges required for an input’s contribution to travel through the mixer, filter and decimator. |
