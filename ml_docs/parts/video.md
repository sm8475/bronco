# Hardware video

`iris` with support for this chip. Firmware `vpu20_4v.mbn`.

| | Formats |
| --- | --- |
| Decode | H.264, HEVC (also 10 bit), VP9, up to 4K. Every picture equal to a software decoder's |
| Encode | H.264, HEVC Main, up to 4K. 47 to 49 dB PSNR on average at normal bitrates |

Android uses AOSP's `v4l2_codec2` with our patch: decoders and encoders, colour description, screen recorder, camera recording.

## Why the encoder froze the phone

The encoder needs a protected memory context (stream `0x2184`). With `arm-smmu.disable_bypass=0` on the command line, a new stream entry
starts as "bypass", which this firmware redirects. For a protected stream that hangs the phone. Without the option it starts as "fault",
as in Motorola's kernel. The option is gone. **Never add it again.**

## What else mattered

- The video node is not `dma-coherent`. The GPU writes its buffers past the CPU caches, so a coherent unit reads old
  lines and shows stripes. Motorola's tree has the property, with another graphics allocator.
- The service must use `DMA_BUF_IOCTL_SYNC` around CPU access to stream buffers.
- After a drain the output port has to stop and start. A mere resume damages reference pictures.
- Every buffer keeps its own timestamp.
- After a jump a picture buffer of the old size must not take a slot of the new size.
- The driver has to ask the firmware for the picture type, or no picture is marked as a key frame and MP4 files are empty.
- RGB input is converted with the matrix and range of the stream. Always BT.601 gave wrong colours in HD.
- H.264 level 5.2 is needed to record the screen at 120 Hz.
- `debug.stagefright.c2-poolmask` must include pool 17, or the decoder has no pictures to write to.
- The module is loaded after the camera modules, by a service.

A crash of the service without a tombstone is its sandbox: a system call that is not in the seccomp list.

## Open

Long playback and recording, measured limits in `media_codecs_c2.xml`, HEVC in `media_profiles_V1_0.xml`, sleep while the driver is in use.
