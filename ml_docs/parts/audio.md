# Audio

The audio processor runs the graph (AudioReach). The kernel loads it from
`qcom/sm8475/<card name>-tplg.bin`. Base is
[esteuwu's topology](https://github.com/esteuwu/audioreach-topology); headphones and DisplayPort are in it but untested.

**The topology with speaker protection contains tuning from Motorola's calibration file, so it is not in any
of our repositories.** `prebuilt/build.sh topology` in `bronco-android` builds it from the copy of that file that
`proprietary/fetch.sh` downloads. Without a topology there is no sound card. postmarketOS has no package for it yet.

## Speakers and their protection

The right speaker is at the bottom, the left one is also the earpiece. Stock lets the audio processor
measure voltage and current of each speaker and lowers the level before the coil gets too hot. Only this makes loud playback safe.

- The kernel part is Srinivas Kandagatla's series from the mailing list. This processor knows only the older module ids: protection
  `0x0700109D`, feedback `0x0700109E` (newer chips `0x070010E2`, `0x070010E3`), with the same parameters.
- **The driver holds the amplifier at 0 dB** until it has measured coil values and the feedback of both speakers.
- Calibration measures the coil resistance in silence: about 5.45 ohm for both speakers of the test phone. It needs +15 dB at the
  amplifier; at a quiet level it never gets past "warming up".
- Proof that it works: with a wrong resistance of 4.05 ohm the processor believed the coil was at 112 °C and lowered a chime by 30 to 38 dB. Do
  not try much lower values: estimates above 200 °C are ignored.
- Levels in use: PA 29, digital 84 on both. Up to 4 % distortion on the left alone. The owner accepted that.
- Feedback that is lost during playback is noticed only at the next start.
- The values belong to one phone and are stored on it. **Each phone needs its own calibration**; there is no comfortable way for that yet.

## Pops

Both causes are fixed in the driver:

1. `PA Volume` 1 to 14 are gain codes that the vendor never uses.
2. Starting the amplifier at a high gain, or changing it by many steps. The driver now starts at the lowest gain and
   ramps.

An amplifier also must not start before its SoundWire port is set up.

## Traps

- Never read amplifier registers through debugfs while sound plays. It threw one amplifier off the bus.
- The amplifier's temperature cannot be read while it plays; the driver repeats the last value.
- The processor takes periods in steps of 10 ms and always two speaker channels.
- An underrun must not send the speaker tuning twice. The processor refuses it and the stream stays silent.
- After an idle clock stop the speaker bus reports a clash and the amplifiers drop off, so it is kept
  running. This costs power and is a workaround.
- Speaker tests: say the level first, begin with a soft chime (never a loud tone), stop above 3 % third harmonic or at 45 °C.

## Microphones

Two: AMIC1 on ADC1, AMIC5 on ADC4. Switch the unused one off; an ADC that is on without power gives zeros.
`TX DEC0 MUX` must be `SWR_MIC`.

## Open

Calibration for other phones, equalizer (tried, judged unnecessary), 21 dB compander mode, headset detection, sound in calls,
Bluetooth calls, USB-C headphones.
