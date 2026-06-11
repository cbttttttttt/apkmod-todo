# APKMod Tool — Android APK 解包 / 修改 / 重打包 工具

针对 Android Todo App (`com.example.todo_app`) 的 APK 修改自动化工具，展示完整的 APK 逆向工程流程。

## 功能

使用 **APKTool** 完成以下全流程：

| 步骤 | 脚本 | 说明 |
|------|------|------|
| **① 解包** | `01_decompile.sh` | `apktool d` 将 APK 反编译为 smali 代码和资源 |
| **② 修改** | `02_modify.sh` | 修改 smali 代码和资源文件 |
| **③ 重打包** | `03_rebuild.sh` | `apktool b` 回编 → `apksigner` 签名 → `zipalign` 对齐 |
| **④ 验证** | `04_verify.sh` | 安装到设备/模拟器并验证修改生效 |

## 修改内容

本工具对 Todo App 进行以下 3 项修改：

1. **应用名称** — `TODO_APP` → `TODO_APP(MODIFIED)`（`strings.xml`）
2. **按钮文本** — `ADD` → `ADD+`（Compose UI 的 smali 代码）
3. **版本号** — `1.0` → `1.0-modified`（`apktool.yml`）

## 环境要求

- **Java** 8+（已测试 Java 21）
- **apktool.jar** ([下载](https://apktool.org/docs/install))
- **Android SDK** build-tools（含 `apksigner`、`zipalign`）
- **ADB**（验证步骤需要连接设备/模拟器）

## 快速开始

```bash
# 1. 将 APK 放入 apk/ 目录
cp app-debug.apk apk/

# 2. 一键全流程
./run.sh all

# 或分步执行：
./run.sh 1    # 解包
./run.sh 2    # 修改
./run.sh 3    # 重打包 + 签名
./run.sh 4    # 安装并验证

# 3. 交互式菜单模式
./run.sh
```

## 项目结构

```
apkmod-todo/
├── run.sh                  # 主入口（菜单/命令行模式）
├── config.sh               # 路径配置
├── setup.sh                # 环境检测
├── apk/                    # 存放源 APK
├── apk_decompiled/         # 解包输出（自动生成）
├── output/                 # 修改后 APK（自动生成）
│   ├── app-modified.apk          # 已签名 APK
│   └── app-modified-aligned.apk  # 对齐后的最终 APK
├── signing/                # 调试用 keystore（自动生成）
└── scripts/
    ├── 01_decompile.sh     # 解包
    ├── 02_modify.sh        # 代码修改
    ├── 03_rebuild.sh       # 重打包 + 签名
    └── 04_verify.sh        # 安装验证
```

## 技术原理

### APKTool 解包

```bash
apktool d app.apk -o output_dir/
```

将 DEX 字节码反编译为 **smali** 汇编代码，资源文件解压为原始格式（XML、图片等）。

### Smali 修改

Smali 是 DEX 字节码的可读汇编形式。例如修改按钮文本：

```smali
; 修改前
const-string v3, "ADD"

; 修改后
const-string v3, "ADD+"
```

### APK 重打包与签名

```bash
# 回编
apktool b output_dir/ -o unsigned.apk

# 签名（API 34+ 需要 APK Signature Scheme v2/v3）
apksigner sign --ks debug.keystore --out signed.apk unsigned.apk

# 对齐（4字节对齐优化）
zipalign -v -p 4 signed.apk aligned.apk
```

### 验证方法

| 验证项 | 方法 |
|--------|------|
| 资源修改 | `grep app_name strings.xml` |
| Smali 修改 | `grep "ADD+" smali/*.smali` |
| 签名验证 | `apksigner verify app.apk` |
| 运行时验证 | 安装后查看应用名称和按钮文本 |

## 在模拟器上验证

1. 启动模拟器（确保 ADB 可连接）
2. `./run.sh 4` 自动安装并启动
3. 观察应用标题是否为 "TODO_APP(MODIFIED)"
4. 观察 ADD 按钮是否变为 "ADD+"

## License

MIT
