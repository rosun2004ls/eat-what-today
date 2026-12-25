"""把 classes.dex 合并进 aapt2 产出的 APK。

用 Python 的 zipfile 而不是 .NET 的 ZipFile.Update：后者写出的包
zipalign 读不进去（报 "Unable to open as zip archive"）。
resources.arsc 保持 STORED（不压缩），这是 Android 官方推荐的做法。
"""
import sys
import zipfile

base_apk, dex_path, out_apk = sys.argv[1], sys.argv[2], sys.argv[3]

with zipfile.ZipFile(base_apk) as zin, zipfile.ZipFile(
    out_apk, "w", zipfile.ZIP_DEFLATED, compresslevel=9
) as zout:
    for item in zin.infolist():
        if item.filename == "classes.dex":
            continue
        compress = zipfile.ZIP_STORED if item.filename == "resources.arsc" else zipfile.ZIP_DEFLATED
        zout.writestr(item.filename, zin.read(item.filename), compress_type=compress)
    zout.write(dex_path, "classes.dex")

print("repacked ->", out_apk)
