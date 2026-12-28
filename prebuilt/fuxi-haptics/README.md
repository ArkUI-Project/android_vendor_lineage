# 小米 13（fuxi）触感调校与 HyperOS 波形提取

`lineage_fuxi` 和 `lineage_fuxi_gms` 默认使用设备 vendor 自带的波形，直接编译即可使用马达调校。其他机型不加载这里的规则。

**想使用额外的四个 HyperOS 原厂波形，请从自己取得的米 13 完整固件中提取。** 公开仓库只提供导入工具、校验值和静音占位文件。请勿把提取的文件提交到 Git。发布包含这些文件的 ROM 前，请自行确认再分发许可。

## 1. 准备环境

在 Linux 或 WSL 的 Bash 中进入 Android 源码根目录（包含 `frameworks/` 和 `vendor/`）。以下命令在同一个终端依次执行，无需连接手机、刷机或挂载分区。准备 Python 3、`file` 和 `erofs-utils`。已经有解包好的 `odm/firmware` 目录可直接跳到第 4 步。

```bash
HAPTICS="$PWD/vendor/lineage/prebuilt/fuxi-haptics"
WORK=$(mktemp -d)
IMAGE="$WORK/odm.img"
echo "临时目录 $WORK"
```

## 2. 获取 odm.img（任选一种）

### A. 完整 OTA 包（推荐）

已验证小米 13 国际版 `OS3.0.307.0.WMCMIXM` 的完整 OTA。请使用包含 `payload.bin` 的完整包，增量包还需要旧分区镜像。将下方路径改为自己的 ZIP 路径。WSL 中 Windows 的 C 盘对应 `/mnt/c/`。

以下命令读取 ZIP 中未压缩的 `payload.bin` 偏移量，使用源码树自带的工具只提取 ODM。建议至少预留 3 GiB 临时空间。

```bash
OTA="/path/to/fuxi_global-ota_full-OS3.0.307.0.WMCMIXM-user-16.0-9fc6b1672f.zip"
EXTRACTOR="$PWD/prebuilts/extract-tools/linux-x86/bin/ota_extractor"
OFFSET=$(python3 - "$OTA" <<'PY'
import struct, sys, zipfile
with zipfile.ZipFile(sys.argv[1]) as z:
    item = z.getinfo("payload.bin")
    if item.compress_type != zipfile.ZIP_STORED:
        sys.exit("payload.bin is compressed")
    z.fp.seek(item.header_offset + 26)
    name, extra = struct.unpack("<HH", z.fp.read(4))
    print(item.header_offset + 30 + name + extra)
PY
) && "$EXTRACTOR" --payload="$OTA" --payload_offset="$OFFSET" \
    --partitions=odm --single_thread --output_dir="$WORK"
```

如果提示 `payload.bin is compressed`，另预留约 7 GiB 并改用以下命令。若已成功提取，请跳过这段。

```bash
unzip -p "$OTA" payload.bin > "$WORK/payload.bin" &&
    "$EXTRACTOR" --payload="$WORK/payload.bin" --partitions=odm \
    --single_thread --output_dir="$WORK"
```

### B. 已有 ODM 镜像或线刷包

已有 `odm.img` 或 `odm_a.img` 时，将第 3 步的 `IMAGE` 改成它的绝对路径即可。若线刷包只有 `images/super.img`，可使用 AOSP 的 `simg2img`、`lpdump` 和 `lpunpack`。请先把这些工具加入 PATH，并为转换后的镜像预留足够空间（建议 12 GiB 以上）。

```bash
SUPER="/path/to/images/super.img"
if file "$SUPER" | grep -qi 'Android sparse'; then
    simg2img "$SUPER" "$WORK/super.raw.img" && SUPER="$WORK/super.raw.img"
fi
lpdump "$SUPER" | grep 'Name: odm'
```

按输出选择有数据的分区名。以下以 `odm_a` 为例，若分区名是 `odm` 就修改 `PART`。

```bash
PART=odm_a
lpunpack -p "$PART" "$SUPER" "$WORK"
IMAGE="$WORK/$PART.img"
```

## 3. 从 EROFS 镜像取出 firmware

```bash
file "$IMAGE"
```

确认输出包含 `EROFS` 后执行以下命令。支持 `--path` 的版本只解出固件目录，旧版则解出整个分区。若镜像类型不同，请先用对应文件系统工具解包。

```bash
if fsck.erofs --help 2>&1 | grep -q -- '--path='; then
    fsck.erofs --extract="$WORK/odm-fs" --path=/firmware "$IMAGE"
else
    fsck.erofs --extract="$WORK/odm-fs" "$IMAGE"
fi
find "$WORK/odm-fs" -name '6_ringTone1_P_RTP.bin'
```

## 4. 导入和校验

将 `FW` 设为直接包含下表四个文件的目录。若跳过前几步，先在源码根目录设置 `HAPTICS="$PWD/vendor/lineage/prebuilt/fuxi-haptics"`，再手动指定 `FW`。

| HyperOS 原文件 | 字节数 | 导入后的文件 |
| --- | ---: | --- |
| `6_ringTone1_P_RTP.bin` | 437 | `primitive_effect_4.bin` |
| `7_ringTone2_P_RTP.bin` | 169 | `primitive_effect_6.bin` |
| `8_ringTone3_P_RTP.bin` | 217 | `primitive_effect_8.bin` |
| `9_ringTone4_P_RTP.bin` | 304 | `primitive_effect_7.bin` |

```bash
# 第 3 步解包后自动定位。已有固件目录时改成 FW="/path/to/odm/firmware"。
FW=$(find "$WORK/odm-fs" -type f -name '6_ringTone1_P_RTP.bin' -printf '%h\n' -quit)
test -n "$FW" && python3 "$HAPTICS/import.py" "$FW" &&
    python3 "$HAPTICS/import.py" --check "$FW"
```

两次都应输出编号 0、4、6、7、8，时长依次为 1、19、8、13、10 ms。编号 0 是静音占位。确认校验成功后，按项目正常流程编译完整固件。临时目录不参与构建。

- `Unexpected fuxi waveform` 表示原文件 SHA-256 不匹配。核对机型和固件版本，保留脚本里的校验值。
- `Unexpected local file` 表示已存在不同内容。先备份并移出冲突文件，再重新导入。
- 构建规则只检查四个文件是否齐全，哈希由导入脚本校验。缺少任一文件时整组回退到 vendor 默认配置。要恢复默认配置，请将四个扩展文件移出本目录，保留编号 0，再重新编译。
- 装机后进入 **设置 → 声音和振动 → 马达调校**。两种配置都有此入口。用 `adb shell dumpsys vibrator_manager` 查看 `supportedPrimitives`，扩展版的 `QUICK_RISE` 为 19 ms，默认版为 29 ms。

## Mapping

Existing vendor effects 0 through 5 match the extracted ODM reference byte for byte.
Use signed 8-bit 24000 Hz QTI FIFO data. Duration in this HAL is floor(bytes / 24) + 1 ms.
The stock reference has short non-empty files at indices 6 through 9 and empty placeholders
at 10 through 20. Android reserves 6 through 20 for ringtones. Never send those IDs
for touch feedback. The extra samples are assigned to composition primitives.

| Primitive | Standard vendor / ms | With local ODM / ms |
| --- | --- | --- |
| 0 NOOP | silent / 1 | silent / 1 |
| 1 CLICK | vendor 0 / 16 | vendor 0 / 16 |
| 2 THUD | vendor 3 / 11 | vendor 3 / 11 |
| 3 SPIN | vendor 1 / 19 | vendor 1 / 19 |
| 4 QUICK_RISE | vendor 4 / 29 | ODM 6 / 19 |
| 5 SLOW_RISE | vendor 4 / 29 | vendor 4 / 29 |
| 6 QUICK_FALL | vendor 5 / 11 | ODM 7 / 8 |
| 7 TICK | vendor 2 / 13 | ODM 9 / 13 |
| 8 LOW_TICK | vendor 3 / 11 | ODM 8 / 10 |

TEXTURE_TICK uses vendor 2 or ODM 7. These are approximations of the Android primitives.
No voltage, calibration or kernel changes.
The tuning switch controls framework remapping. The HAL primitives remain available
to applications using Android composition even with tuning disabled.

Only isolated non-repeating non-zero steps of 1 to 55 ms with unspecified frequency
qualify. Accept touch usage in the eight named packages or IME feedback usage.
For Dragon Read use a conservative 15 ms limit pending stock trace confirmation.
Feedback type and caller metadata are preserved. Normal vibration policy and scaling
still apply. Third-party keyboards with their own media or custom pattern requests
may ignore the keyboard slider.

## RichTap feasibility (Build 1)

The stock ODM manifest declares IVibrator/default and IVibrator/vibratorfeature together.
The stock init service sets RICHTAP_DEVICE_PATH=/dev/qcom_haptic. Its binary references
libaachaptics.so, libagmdevice.so, android.hardware.vibrator-V1-ndk_platform.so and
vendor.hardware.vibratorfeature.IVibratorExt-V1-ndk_platform.so. The AGM library needs
libagmmixer.so. These proprietary dependencies are missing from the inspected Build 1
vendor and ODM output. Existing QTI owns default. Do not install a second default HAL.

The kernel source drivers/input/misc/qcom-hv-haptics.c guards the stream interface
with RICHTAP_FOR_PMIC_ENABLE. Build 1 qcom-hv-haptics.ko strings did not show the
RichTap device name. Verify device node, kernel configuration, SELinux labels and ABI
on hardware before any stream experiment. Do not infer support from sys.haptic.*.
Any future playback backend must share cancellation, permissions, user policy and
exclusive motor ownership with Android. Retain QTI as fallback. No proprietary
service, dynamic HE parser, device node access or SELinux exception is enabled here.

## After the unified build

1. Inspect /vendor/etc/vibrator and dumpsys vibrator_manager. Confirm the nine
   primitive durations above and check the Settings entry under Sound and vibration.
2. Run FrameworksVibratorServicesTests:com.android.server.vibrator.FuxiHapticsTest.
3. Compare the three profiles at equal intensity. Test rapid typing, switches,
   long presses, scrolling and gesture thresholds. Verify independent previews.
4. Turn off system vibration, keyboard vibration and the tuning switches separately.
   Verify user switches, reboot persistence and default reset. Test a non-fuxi product.
5. Verify allowlisted vs other applications, including 15/16, 25/26, 35/36, 45/46
   and 55/56 ms boundaries. Check calls, alarms, notifications and multi-step effects.
   Verify QTI compose cancellation under rapid input and compare latency with Build 1.
