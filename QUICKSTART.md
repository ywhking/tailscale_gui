# Tailscale Flutter GUI - 快速启动指南

## ✅ 已完成

### 1. 项目结构生成
```
tailscale_gui/
├── lib/                          # Flutter 代码
│   ├── main.dart                # 应用入口
│   ├── app.dart                 # 应用配置
│   ├── services/
│   │   ├── ffi_service.dart     # FFI 绑定
│   │   └── tailscale_service.dart # 业务逻辑
│   ├── providers/
│   │   └── connection_provider.dart # 状态管理
│   ├── screens/
│   │   ├── home/home_screen.dart
│   │   ├── devices/devices_screen.dart
│   │   └── settings/settings_screen.dart
│   └── widgets/
│       └── connection/status_card.dart
├── go/                          # Go FFI 桥接
│   ├── go.mod                   # Go 模块
│   └── bridge/
│       └── c_api.go             # C 导出函数
├── ffi/
│   └── tailscale_bridge.h       # C 头文件
├── linux/                       # Linux 构建输出
│   ├── libtailscale.so          # ✅ 已构建 (12MB)
│   └── libtailscale.h           # 生成的头文件
├── pubspec.yaml                 # Flutter 配置
├── Makefile                     # 构建脚本
└── README.md                    # 项目文档
```

### 2. Go 共享库构建 ✅
- **Linux**: `linux/libtailscale.so` (12MB)
- 导出函数:
  - `tailscale_init()` - 初始化
  - `tailscale_connect()` - 连接
  - `tailscale_disconnect()` - 断开
  - `tailscale_get_status()` - 获取状态
  - `tailscale_watch_status()` - 监听状态变化
  - `tailscale_free_string()` - 释放内存

### 3. Flutter UI 实现 ✅
- Material 3 设计
- Riverpod 状态管理
- 连接/断开按钮
- 状态显示卡片
- 底部导航栏

---

## 🚀 下一步

### 运行 Flutter 应用

```bash
cd /home/ywhking/code/tailscale_gui

# 1. 安装 Flutter 依赖
flutter pub get

# 2. 运行桌面端 (Linux)
flutter run -d linux

# 3. 或构建发行版
flutter build linux --release
```

### 继续开发

#### 添加功能
1. **Exit Node 选择**
   - 在 `tailscale_service.dart` 中添加 `getExitNodes()`
   - 创建 `ExitNodeScreen`

2. **设备列表**
   - 从状态解析 peers
   - 创建 `DeviceList` 组件

3. **设置页面**
   - 添加设置选项
   - 保存到本地存储

#### 构建其他平台

**Windows:**
```bash
cd go
GOOS=windows GOARCH=amd64 CGO_ENABLED=1 \
  CC=x86_64-w64-mingw32-gcc \
  go build -buildmode=c-shared -o ../windows/tailscale.dll ./bridge
```

**Android:**
```bash
# 安装 gomobile
go install golang.org/x/mobile/cmd/gomobile@latest
gomobile init

# 构建 AAR
cd go
gomobile bind -target=android/arm64 \
  -o ../android/app/src/main/jniLibs/arm64-v8a/libtailscale.so \
  ./bridge
```

**iOS:**
```bash
cd go
gomobile bind -target=ios \
  -o ../ios/Frameworks/TailscaleBridge.framework \
  ./bridge
```

---

## 📁 生成的文件位置

所有项目文件都在:
```
/home/ywhking/code/tailscale_gui/
```

---

## 🔧 技术栈

| 层级 | 技术 |
|------|------|
| UI | Flutter 3.x + Dart |
| 状态管理 | Riverpod |
| 设计 | Material 3 |
| 后端 | Go 1.21 |
| 通信 | FFI (dart:ffi + cgo) |
| 复用 | Tailscale 官方库 |

---

## 🎯 架构亮点

1. **单一代码库** - 一套 Dart 代码运行在所有平台
2. **复用现有代码** - Go 层直接使用 Tailscale 官方库
3. **高性能** - FFI 直接调用，无序列化开销
4. **类型安全** - Dart/Go 类型自动转换
5. **实时更新** - IPN Bus 事件流驱动 UI

---

## ⚠️ 已知限制

1. **需要 tailscaled** - 应用依赖系统运行的 tailscaled 守护进程
2. **权限** - Linux 需要配置 operator 权限
3. **移动端** - 需要额外配置 VPN Service / Network Extension
4. **包体积** - Go 库约 12MB

---

## 📚 相关文档

- 详细开发计划: `/home/ywhking/code/tailscale/FLUTTER_GO_CROSSPLATFORM.md`
- 快速启动指南: `/home/ywhking/code/tailscale/GUI_QUICKSTART.md`
- 项目 README: `/home/ywhking/code/tailscale_gui/README.md`

---

## ✨ 核心代码

### FFI 调用流程
```dart
// Dart -> Go
final result = bindings.connect();

// Go 执行
func tailscale_connect() *C.char {
    err := lc.EditPrefs(...)
    return C.CString(err.Error())
}

// Dart 处理结果
if (result != nullptr) throw Exception(...)
```

### 状态管理
```dart
// 全局状态流
final connectionProvider = StreamProvider<Status>((ref) {
  return TailscaleService().statusStream;
});

// UI 自动响应
final isConnected = ref.watch(isConnectedProvider);
```

---

**项目已完成基础框架搭建，可以在此基础上继续开发完整功能！**
