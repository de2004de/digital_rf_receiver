# Arty Z7-20 Digital RF Receiver

This VHDL digital downconverter accepts signed 12-bit ADC samples, mixes them into I and Q, filters each channel, and emits a 24-bit signed pair every two clocks.

Read the [illustrated receiver guide](Arty_Z7_Digital_RF_Receiver_Guide.html) in a browser, or open the [editable Markdown edition](Arty_Z7_Digital_RF_Receiver_Guide.md). Both editions include the signal path, port definitions, clock-by-clock example, testbenches and troubleshooting.

## Run the saved simulation

1. Open [digital_rf_receiver.xpr](digital_rf_receiver.xpr) in Vivado 2026.1.
2. Select `decimated_top_sim` as the simulation top and choose **Run Behavioral Simulation**.
3. Read `i_out` and `q_out` when `out_valid` is high. For the supplied eight input samples, the saved run shows (0, 0), (4, 0), (4, −4), and (4, −4).

The design top is `mixer_decimated_top`. The project targets the Arty Z7-20 and the saved receiver testbench uses a 100 MHz clock.