# UI 自动化测试 - 实现计划

## 🎯 核心目标

根据 UI 设计图自动执行 App 端测试 + 视觉比对不一致

## 📐 架构设计

### 1. 核心组件

```
UI-Test-Agent/
├── tools/
│   ├── appium_controller.py      # Appium 控制器（启动、导航、截图）
│   ├── vision_comparator.py      # Claude Vision API 比对工具
│   ├── ui_navigator.py            # AI 自动导航（根据设计图/描述）
│   └── report_generator.py       # 报告生成器
├── workflows/
│   └── ui_test_workflow.py       # UI 测试主流程
├── config/
│   ├── appium_config.json        # Appium 配置
│   └── app_config.json           # App 配置（包名、Activity）
└── SKILL.md                       # Skill 定义
```

### 2. 技术栈

- **Appium**: Android 自动化控制
- **Claude Sonnet 4.5 Vision**: 视觉比对
- **Python**: 核心实现语言
- **OpenCV** (可选): 图像处理和差异高亮

### 3. 工作流程

```
输入设计图 → 解析图片/描述 → 生成导航计划 → 启动 App
    ↓
导航到目标页面 → 截取实时截图 → Vision API 比对
    ↓
提取差异列表 → 严重度分级 → 生成报告 + 高亮图
```

## 🔧 需要的环境

### 必需环境

1. **Android 模拟器或真机**
   - Android Studio Emulator (推荐)
   - Genymotion
   - 真实 Android 设备

2. **Appium Server**
   ```bash
   npm install -g appium
   appium driver install uiautomator2
   ```

3. **Python 依赖**
   ```bash
   pip install appium-python-client
   pip install Pillow
   pip install opencv-python  # 可选，用于差异高亮
   ```

4. **目标 App**
   - APK 文件路径
   - 或已安装的 App 包名

### 可选环境

- **ADB**: Android Debug Bridge（通常随 Android SDK 安装）
- **OpenCV**: 用于生成差异高亮图

## 📥 支持的输入格式

### 格式 1: 单张设计图
```
测试 UI 设计图 C:\designs\login.png
```

### 格式 2: 设计图 + 描述
```
测试登录页 design.png 重点检查按钮颜色为 #FF0000
```

### 格式 3: 设计图 + App 信息
```
测试 UI --design login.png --app com.example.app --activity .MainActivity
```

### 格式 4: 批量测试（文件夹）
```
批量测试 UI 设计图 C:\designs\
```

### 格式 5: 设计图 URL
```
测试 UI 设计图 https://example.com/designs/login.png
```

### 格式 6: 完整参数
```
测试 UI \
  --design login.png \
  --app com.example.app \
  --activity .MainActivity \
  --description "登录页面，包含用户名、密码输入框和登录按钮" \
  --focus "按钮颜色、文字大小、间距"
```

## 🎨 输出格式

### 1. Markdown 报告
```markdown
# UI 测试报告 - 登录页

**测试时间**: 2026-02-27 10:30:00
**设计图**: login.png
**App**: com.example.app

## 差异总览

- 总差异数: 5
- 高严重度: 1
- 中严重度: 2
- 低严重度: 2

## 详细差异

### 1. 按钮颜色不一致 [HIGH]
- **位置**: 登录按钮
- **设计图**: #FF0000 (红色)
- **实际**: #FF5555 (浅红色)
- **建议**: 修改按钮背景色为 #FF0000

### 2. 文字大小不一致 [MEDIUM]
- **位置**: 标题文字
- **设计图**: 24sp
- **实际**: 20sp
- **建议**: 增大标题字体到 24sp
```

### 2. 差异高亮图
- `diff_highlighted.png`: 标注所有差异位置
- `side_by_side.png`: 设计图 vs 实际截图对比

### 3. JSON 数据
```json
{
  "differences": [
    {
      "type": "color",
      "element": "login_button",
      "severity": "HIGH",
      "expected": "#FF0000",
      "actual": "#FF5555"
    }
  ]
}
```

## 🚀 实现步骤

### 阶段 1: 环境检查 ✓
- 检查 Appium 是否安装
- 检查 Android 模拟器/设备是否连接
- 检查 Python 依赖

### 阶段 2: 创建核心工具
1. Appium 控制器
2. Vision 比对工具
3. AI 导航工具
4. 报告生成器

### 阶段 3: 集成 Workflow
- 创建 UI 测试 Skill
- 集成到 main_orchestrator

### 阶段 4: 测试验证
- 使用示例设计图测试
- 生成完整报告

## 📝 使用示例

### 简单用法
```
测试 UI 设计图 login.png
```

### 带描述
```
测试登录页 login.png 检查按钮颜色和文字大小
```

### 批量测试
```
批量测试 UI C:\designs\
```

### 完整参数
```
测试 UI --design login.png --app com.example.app --focus "颜色、间距"
```

## ⚠️ 注意事项

1. **首次运行需要配置**:
   - Appium Server 地址
   - App 包名和 Activity
   - 设备 ID（如果有多个设备）

2. **设计图要求**:
   - 清晰的 UI 设计图
   - 支持格式: PNG, JPG, JPEG
   - 建议分辨率: 与目标设备一致

3. **导航限制**:
   - 需要 App 已安装
   - 需要明确的导航路径或描述
   - 复杂页面可能需要多步导航

## 🔄 后续扩展

- [ ] 支持 iOS 测试
- [ ] 支持 Web 页面测试
- [ ] 支持动画/交互测试
- [ ] 支持多设备并行测试
- [ ] 集成到 CI/CD

---

**现在开始实现！**
