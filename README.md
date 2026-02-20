# Tailscale Flutter GUI

跨平台 Tailscale GUI 客户端，使用 Flutter + Go FFI 构建。

## 项目结构

```
tailscale_gui/
├── lib/                    # Flutter Dart 代码
│   ├── main.dart          # 入口
│   ├── app.dart           # 应用根组件
│   ├── services/          # 服务层
│   │   ├── ffi_service.dart      # FFI 绑定
│   │   └── tailscale_service.dart # 业务逻辑
│   ├── providers/         # 状态管理 (Riverpod)
│   ├── screens/           # 页面
│   ├── widgets/           # UI 组件
│   └── generated/         # 生成的代码
├── go/                    # Go 核心库
│   ├── bridge/           # FFI 桥接层
│   │   └── c_api.go      # C 导出函数
│   └── go.mod            # Go 模块
├── ffi/                   # FFI 配置
│   └── tailscale_bridge.h # C 头文件
├── linux/                 # Linux 输出
├── windows/               # Windows 输出
└── Makefile              # 构建脚本
```

## 快速开始

### 1. 安装依赖

```bash
cd tailscale_gui
make deps
```

### 2. 构建 Go 共享库（桌面端）

**Linux:**
```bash
cd go/bridge
go build -buildmode=c-shared -o ../../linux/libtailscale.so .
```

**Windows:**
```bash
cd go/bridge
go build -buildmode=c-shared -o ../../windows/tailscale.dll .
```

### 3. 运行 Flutter 应用

```bash
# Linux
flutter run -d linux

# Windows
flutter run -d windows
```

## 功能

- ✅ 连接/断开 Tailscale
- ✅ 显示连接状态
- ✅ 显示 Tailnet 名称
- ✅ 显示本机 IP
- ✅ 响应式 Material 3 UI
- 🔄 Exit Node 选择（开发中）
- 🔄 设备列表（开发中）

## 技术栈

- **UI**: Flutter 3.x + Material 3
- **状态管理**: Riverpod
- **后端**: Go (复用 Tailscale 官方库)
- **跨平台通信**: FFI (dart:ffi)

## 支持平台

| 平台 | 状态 |
|------|------|
| Linux | ✅ 可用 |
| Windows | ✅ 可用 |
| Android | 🔄 需配置 gomobile |
| iOS | 🔄 需配置 gomobile |
| macOS | 🔄 需配置 |

## 开发

```bash
# 运行桌面端
make run

# 构建 Linux
make build-linux

# 构建 Windows
make build-windows
```

## License

BSD-3-Clause
