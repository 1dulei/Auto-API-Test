# Auto-API-Test Skill

**全自动接口测试 Agent**

## 描述

根据提供的接口文档（OpenAPI/Swagger）和技术文档（业务规则、状态机、依赖关系），自动完成全接口端到端测试。支持登录认证、参数自动获取、链式依赖调用、失败自动迭代修复、生成专业测试报告。**完全自主执行，无需用户干预中间过程。**

**🆕 新功能**: 现已集成禅道 BUG 自动创建！测试发现严重问题时，可自动在禅道上创建 BUG，包含完整的错误信息、复现步骤和测试环境。

## 触发关键词

- `测试接口`
- `跑接口测试`
- `全自动接口测试`
- `测试 [模块名] 接口`
- `接口测试 [文档URL]`
- `auto api test`

## 参数

### 必填参数

- `--openapi <URL|PATH>`: 接口文档 URL 或本地路径
  - 支持格式: OpenAPI 3.0, Swagger 2.0, JSON
  - 示例: `http://api.example.com/doc.html` 或 `./api-docs.json`

- `--tech-doc <PATH|URL>`: 技术文档文件路径或 URL
  - 支持格式: Markdown, PDF, TXT
  - 包含: 业务规则、状态机、依赖关系、前置条件、异常处理

### 可选参数

- `--focus-module <MODULE>`: 指定测试模块名（默认: 全接口）
  - 示例: `L3`, `儿歌`, `K1`, `advanced`, `nursery`

- `--max-iterations <NUMBER>`: 失败重试轮数（默认: 8）
  - 每个失败端点最多尝试 N 轮修复

- `--report-name <FILENAME>`: 报告文件名（默认: `LATEST_AUTO_API_REPORT.md`）

- `--base-url <URL>`: API 基础地址（如果文档中未指定）
  - 示例: `http://81.70.142.90:8000`

- `--auth-type <TYPE>`: 认证类型（默认: 自动识别）
  - 可选: `bearer`, `basic`, `apikey`, `oauth2`

- `--credentials <JSON>`: 登录凭证（JSON 格式）
  - 示例: `{"userId":"test","password":"123456","sn":"123"}`

- `--create-zentao-bugs`: 自动创建禅道 BUG（默认: 关闭）
  - 测试发现严重问题时，自动在禅道上创建 BUG

- `--zentao-config <PATH>`: 禅道配置文件路径（默认: `./integrations/zentao/zentao-config.json`）
  - 包含禅道地址、Token、产品ID等配置

## 使用示例

### 示例 1: 基础用法（最简单）

```
测试接口 --openapi http://api.example.com/v3/api-docs --tech-doc ./tech-spec.md
```

### 示例 2: 指定模块测试

```
测试 L3 接口 --openapi ./api-docs.json --tech-doc ./L3-spec.md --focus-module advanced
```

### 示例 3: 完整参数

```
全自动接口测试 \
  --openapi http://81.70.142.90:8000/v3/api-docs \
  --tech-doc ./L3-tech-doc.md \
  --focus-module advanced \
  --max-iterations 10 \
  --report-name L3_TEST_REPORT.md \
  --base-url http://81.70.142.90:8000 \
  --credentials '{"userId":"18810007664","password":"123456","sn":"123"}'
```

### 示例 4: 自然语言触发

```
帮我测试一下 L3 进阶学习模块的所有接口，文档在 http://81.70.142.90:8000/doc.html
```

### 示例 5: 测试并自动创建禅道 BUG 🆕

```
测试 L3 接口 \
  --openapi ./api-docs.json \
  --tech-doc ./L3-spec.md \
  --create-zentao-bugs
```

或自然语言：

```
测试 L3 接口并自动创建禅道 BUG
```

## 执行流程

### 阶段 1: 文档解析 (自动)

1. 读取 OpenAPI 文档，提取:
   - 所有端点路径和方法
   - 参数定义（query, path, body）
   - 枚举值和约束
   - 认证方式
   - 响应结构

2. 读取技术文档，提取:
   - 业务规则和状态机
   - 端点依赖关系
   - 前置条件
   - 参数获取链
   - 异常码含义

### 阶段 2: 认证与初始化 (自动)

1. 识别登录端点（如 `/auth/login`, `/login`, `/token`）
2. 使用提供的凭证执行登录
3. 提取 Token/Session ID
4. 解析 Token 获取用户信息（如 loginId）

### 阶段 3: 参数获取链 (自动)

1. 识别参数依赖关系:
   ```
   登录 → userId/token
     ↓
   获取课程 → courseId
     ↓
   获取主题 → topicId
     ↓
   获取专项 → specialType
   ```

2. 按依赖顺序调用前置接口
3. 动态提取真实业务参数
4. 构建参数池供后续测试使用

### 阶段 4: 端点测试 (自动)

对每个端点执行:

1. **正常场景测试**:
   - 使用有效参数
   - 验证响应结构
   - 检查数据完整性

2. **边界值测试**:
   - 最小值/最大值
   - 空值/null
   - 特殊字符

3. **错误场景测试**:
   - 缺失必填参数
   - 无效参数值
   - 认证失败
   - 权限不足

4. **状态依赖测试**:
   - 未完成 → 完成 → 奖励
   - 未解锁 → 已解锁
   - 初始化 → 进行中 → 结束

### 阶段 5: 失败自动修复 (自动)

遇到失败时，自动尝试:

1. **参数组合枚举**:
   - 尝试所有有效的枚举值组合
   - 示例: `specialType` × `moduleType` 的笛卡尔积

2. **前置接口调用**:
   - 检查是否需要先调用其他接口
   - 自动补充缺失的前置步骤

3. **状态模拟**:
   - 如果需要特定状态，尝试模拟完成流程
   - 示例: 先 `initStudy` 再 `exitStudy`

4. **业务 ID 切换**:
   - 尝试其他可用的 topicId/courseId
   - 从已解锁列表中选择

5. **迭代修复**:
   - 最多尝试 `--max-iterations` 轮
   - 每轮记录尝试过的方案，避免重复

### 阶段 6: 报告生成 (自动)

生成包含以下内容的专业报告:

1. **执行摘要**:
   - 总端点数、成功率、覆盖率
   - 按类别/优先级统计
   - 生产就绪度评估

2. **详细测试结果**:
   - 每个端点的请求/响应示例
   - 真实数据展示
   - 成功/失败状态

3. **问题分析**:
   - 失败端点列表
   - 根因分析（引用文档章节）
   - 严重度分级

4. **修复建议**:
   - 短期方案（立即可执行）
   - 中期优化（1-2 周）
   - 长期改进（架构级）

5. **回归测试清单**:
   - 核心功能 (P0)
   - 重要功能 (P1)
   - 次要功能 (P2)
   - 异常场景

## 输出文件

### 主报告

- **LATEST_AUTO_API_REPORT.md** (或自定义名称)
  - 完整的专业测试报告
  - Markdown 格式，易于阅读和分享

### 数据文件

- **AUTO_API_PARAMS.json**
  - 参数获取链和所有提取的参数
  - 用于复现测试或调试

- **AUTO_API_RESULTS.json**
  - 所有端点的原始响应数据
  - JSON 格式，便于程序化分析

- **AUTO_API_CONTEXT.json**
  - 测试上下文（token, userId, 环境信息）
  - 用于后续测试或问题排查

## 执行规则

### 完全自主原则

1. **无需用户干预**: 从文档解析到报告生成，全程自动
2. **智能决策**: 根据文档和响应自动调整测试策略
3. **失败自愈**: 遇到问题自动尝试多种修复方案
4. **详细记录**: 所有决策和尝试都记录在报告中

### 停止条件

只有以下情况才停止测试:

1. ✅ 所有端点测试完成（成功或失败）
2. ❌ 某个端点达到最大迭代次数仍失败
3. ❌ 无法获取必需的认证凭证
4. ❌ 文档格式无法解析

### 质量保证

1. **数据真实性**: 所有参数从真实接口获取，无 mock
2. **依赖正确性**: 严格按照依赖关系执行
3. **结果可复现**: 保存完整的参数和上下文
4. **报告专业性**: 可直接提供给开发团队

## 技术实现

### 核心算法

```
function autoApiTest(openapi, techDoc, options):
    # 1. 解析文档
    endpoints = parseOpenAPI(openapi)
    rules = parseTechDoc(techDoc)
    
    # 2. 认证
    token = authenticate(rules.authEndpoint, options.credentials)
    
    # 3. 构建参数链
    params = buildParamChain(endpoints, rules, token)
    
    # 4. 测试所有端点
    results = []
    for endpoint in endpoints:
        if options.focusModule and endpoint.module != options.focusModule:
            continue
        
        result = testEndpoint(endpoint, params, rules)
        
        # 5. 失败自动修复
        if not result.success:
            result = autoFix(endpoint, params, rules, options.maxIterations)
        
        results.append(result)
    
    # 6. 生成报告
    report = generateReport(results, params, rules)
    saveReport(report, options.reportName)
    
    return report
```

### 参数获取链算法

```
function buildParamChain(endpoints, rules, token):
    params = { token: token }
    
    # 解析 token 获取 userId
    params.userId = parseToken(token).loginId
    
    # 按依赖顺序获取参数
    for dependency in rules.dependencies:
        endpoint = findEndpoint(endpoints, dependency.path)
        response = callEndpoint(endpoint, params)
        
        # 提取参数
        params[dependency.paramName] = extractParam(response, dependency.selector)
    
    return params
```

### 失败自动修复算法

```
function autoFix(endpoint, params, rules, maxIterations):
    for iteration in range(maxIterations):
        # 策略 1: 枚举参数组合
        if endpoint.hasEnumParams:
            for combo in enumerateParamCombinations(endpoint):
                result = testEndpoint(endpoint, {**params, **combo}, rules)
                if result.success:
                    return result
        
        # 策略 2: 调用前置接口
        if endpoint.hasDependencies:
            for dep in endpoint.dependencies:
                callEndpoint(dep, params)
            result = testEndpoint(endpoint, params, rules)
            if result.success:
                return result
        
        # 策略 3: 切换业务 ID
        if endpoint.requiresBusinessId:
            for altId in getAlternativeIds(params):
                result = testEndpoint(endpoint, {**params, **altId}, rules)
                if result.success:
                    return result
    
    return result  # 最终失败
```

## 示例场景

### 场景 1: L3 进阶学习模块测试

**输入**:
```
测试 L3 接口 \
  --openapi http://81.70.142.90:8000/v3/api-docs \
  --tech-doc ./L3-tech-doc.md \
  --credentials '{"userId":"18810007664","password":"123456","sn":"123"}'
```

**执行过程**:
1. 解析 13 个 `/advanced/*` 端点
2. 登录获取 token → 解析得到 `userId=kids06057664`
3. 获取 courseId=5 → topicId=86
4. 测试所有端点，initStudy/exitStudy 成功
5. picBookCards 失败 → 自动尝试添加 courseId 参数
6. claimReward 失败 → 识别为业务规则限制

**输出**:
- 成功率: 84.62% (11/13)
- 生产就绪度: 8.5/10 ✅
- 报告: `LATEST_AUTO_API_REPORT.md`

### 场景 2: 儿歌模块测试

**输入**:
```
测试儿歌接口 --openapi ./api-docs.json --tech-doc ./nursery-spec.md
```

**执行过程**:
1. 解析 `/nurserySong/*` 端点
2. 自动识别需要 songId 参数
3. 调用 `/nurserySong/list` 获取 songId
4. 测试播放、收藏、评论等功能
5. 自动处理依赖（先播放再评论）

### 场景 3: 完整系统测试

**输入**:
```
全自动接口测试 --openapi http://api.example.com/v3/api-docs --tech-doc ./full-spec.md
```

**执行过程**:
1. 解析所有模块（100+ 端点）
2. 按模块分组测试
3. 自动处理跨模块依赖
4. 生成分模块报告 + 总报告

## 最佳实践

### 1. 技术文档编写建议

技术文档应包含:

```markdown
# 模块技术文档

## 1. 认证方式
- 登录端点: POST /auth/login
- 参数: userId, password, sn
- 返回: token (JWT)
- 注意: 业务接口需使用 token 中的 loginId

## 2. 参数依赖链
登录 → userId (从 token.loginId)
  ↓
GET /resource/courses → courseId
  ↓
GET /advanced/topicStatus → topicId
  ↓
POST /advanced/initStudy

## 3. 业务规则
- 主题解锁: unlocked=true 可直接学习
- 奖励领取: completedCount = totalCount
- 学习流程: initStudy → exitStudy (必须按顺序)

## 4. 枚举值
- specialType: WORD, SENTENCE, DIALOGUE, READING
- moduleType: PREVIEW, STUDY, TEST
- quizType: UNIT_QUIZ, ADVANCED_WORD_QUIZ

## 5. 异常码
- 400: 参数错误
- 401: 未授权
- 404: 资源不存在
```

### 2. 凭证管理

**方式 1: 命令行传递**
```
--credentials '{"userId":"test","password":"123456"}'
```

**方式 2: 环境变量**
```bash
export API_CREDENTIALS='{"userId":"test","password":"123456"}'
测试接口 --openapi ./api-docs.json --tech-doc ./spec.md
```

**方式 3: 配置文件**
```json
// credentials.json
{
  "userId": "test",
  "password": "123456",
  "sn": "123"
}
```
```
测试接口 --openapi ./api-docs.json --tech-doc ./spec.md --credentials @credentials.json
```

### 3. 持续集成

**Jenkins Pipeline**:
```groovy
stage('API Test') {
    steps {
        sh '''
            openclaw run "测试接口 \
              --openapi http://api.example.com/v3/api-docs \
              --tech-doc ./tech-spec.md \
              --credentials @credentials.json \
              --report-name API_TEST_${BUILD_NUMBER}.md"
        '''
        
        publishHTML([
            reportDir: '.',
            reportFiles: 'API_TEST_*.md',
            reportName: 'API Test Report'
        ])
    }
}
```

**GitHub Actions**:
```yaml
- name: Run API Tests
  run: |
    openclaw run "全自动接口测试 \
      --openapi ${{ secrets.API_DOCS_URL }} \
      --tech-doc ./docs/tech-spec.md \
      --credentials '${{ secrets.API_CREDENTIALS }}'"
    
- name: Upload Report
  uses: actions/upload-artifact@v2
  with:
    name: api-test-report
    path: LATEST_AUTO_API_REPORT.md
```

## 故障排查

### 问题 1: 无法解析 OpenAPI 文档

**症状**: "Failed to parse OpenAPI document"

**解决方案**:
1. 检查文档 URL 是否可访问
2. 确认文档格式（OpenAPI 3.0 / Swagger 2.0）
3. 尝试下载文档到本地: `curl -o api-docs.json <URL>`
4. 使用 `--openapi ./api-docs.json` 指定本地文件

### 问题 2: 登录失败

**症状**: "Authentication failed"

**解决方案**:
1. 检查凭证是否正确
2. 确认登录端点路径（查看技术文档）
3. 检查是否需要额外参数（如 sn, deviceId）
4. 查看详细错误信息: `--verbose`

### 问题 3: 参数获取失败

**症状**: "Failed to extract parameter: courseId"

**解决方案**:
1. 检查前置接口是否成功
2. 确认参数提取路径（如 `data[0].id`）
3. 在技术文档中明确说明参数获取方式
4. 使用 `--debug` 查看详细日志

### 问题 4: 所有端点都失败

**症状**: "Success rate: 0%"

**解决方案**:
1. 检查 token 是否有效
2. 确认 userId 是否正确（可能需要从 token 中提取）
3. 检查 API 基础地址是否正确
4. 查看第一个失败端点的详细错误

## 版本历史

- **v1.0.0** (2026-02-27): 初始版本
  - 支持 OpenAPI 3.0 文档解析
  - 自动认证和参数获取
  - 失败自动修复（最多 8 轮）
  - 生成专业测试报告

## 许可证

MIT License

## 作者

OpenClaw AI Assistant

## 反馈

如有问题或建议，请在 OpenClaw 社区反馈。
