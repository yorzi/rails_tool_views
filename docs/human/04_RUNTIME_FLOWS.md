# 运行流程

```mermaid
sequenceDiagram
  participant H as Host/可选工具
  participant R as Registry
  participant D as Rails 数据库
  participant B as 浏览器
  H->>R: component + props + 可信 scope
  R->>D: 授权后创建/去重 Surface
  D-->>H: 独立展示引用
  H->>B: 可信组件 HTML
  B->>D: 动作 + revision + key + CSRF
  D->>D: 重新授权、事务 handler/状态/回执
  D-->>B: JSON、Surface 内 Turbo 更新或 HTML 303/完整纠错页
  D-->>H: 可选结构化 AgentInteraction
```

刷新只读取持久化数据，不调用模型。重复 key 返回已有回执；不同参数复用 key 被拒；过期 revision 返回冲突并显示当前状态。权限失败不泄漏 props。组件摘要变化显示兼容性错误而保留数据。

后续交互可同步投递，也可由 host 关闭 auto_deliver 后在 Active Job 调用 deliver。pending/failed/completed 与选项保存分开。失败可明确重试；重试前再次授权，使用同一 delivery key。RubyLLM continuation 使用新的 user turn，拒绝混入未完成 tool round。

客户表单：批准的 draft props → 人工修正 → 严格字段 schema → host 校验。错误反馈 422 并保留批准输入，Surface revision 不变；有效提交在同事务创建 Customer、记录 customer_id 和幂等回执。第二次不同 key 也不能重复提交已完成的表单。

工单：可信 staff scope → 有界 query → 返回安全 ID/subject/status → renderer 重新解析关联。查看/分配是确定性动作；草拟只产生显式 interaction，离线 host Agent 写 draft。人工编辑/批准后，lead 勾选确认才能写本地 outbox；没有发送服务。另一个租户、已撤销角色、错误账户关联、伪造 source/action 都被拒绝。

结果：候选版本 → edit 新增不可变版本 → regenerate 明确 interaction → Agent 检查原始业务版本和接受状态再新增版本。Surface revision 与 artifact version 分开，另一 Surface 的过时请求也会冲突。失败续接保留人工修改；重启后可重试。accept 锁定当前版本；export 只对该接受版本生成主应用文本记录，下载再次授权。导出失败回滚并允许原 key 重试。进一步创作通过新 draft 开始。

0.2 HTML：直接读取 Surface 返回完整 Engine 页面；动作成功 303 返回可读来源页或 Surface。422/409 等错误在重新授权后保留表单，纠正后提交避开 POST-only 来源地址；跨身份只显示完整通用错误页，不泄漏 props。嵌入 helper 和 Turbo 仍返回片段，Engine layout 不依赖 embedding controller 的实例变量。

## 0.3 关闭与投递

close/abandon：scoped restore → read 与专用 operation policy → Surface lock → 再授权/状态检查 → 保护 delivering/uncertain → 可选 abandon pending/failed → 一次关闭/revision。重复关闭保持最初决定。dispatch 在相同锁内先检查历史回执，再拒绝关闭后的新动作。deliver 在 Surface/interaction 锁内认领，回调在事务外；过期 delivering 被回收时持久标记不确定性。旧 worker 完成回写不清除标记。本版不声称修复投递 exactly-once。

WORK-20261019-02：purge_closed 先限定 scope/cutoff/deadline 与 batch，再逐 Surface 加锁复查 retention policy 和终态安全性；预览零 Engine 写入，apply 删除两类子记录并清空 payload/标记 purged。单 Surface 失败整体回滚，已完成批次可重试。旧关联命中 tombstone 返回 410，不创建新 Surface；另一个 scope 仍 404。

## 0.4 投递恢复

claim（Surface→interaction lock，attempts+1）→ 提交 → adapter（无外层事务）→ 按 id/status/attempts 条件确认。仅当前 attempt 的成功/失败发终态通知；旧回调只读回当前结果，不覆盖新 claim。host job 从可信 staff 重新解析 scope；进程在业务 effect/receipt commit 后退出时，租约到期重试同一 key，由 host receipt 避免第二次 effect。uncertain 仍保护清理，不凭 fence 推断旧 worker 停止。

动作反馈：handler返回state/可选notice → 事务校验/保存state与精确回执（含notice）→ action.executed(replayed:false)；命中回执跳过handler并发送replayed:true。JSON返回notice，Turbo在既有status显示；HTML303将notice经scope绑定flash交给下一页helper消费。刷新只读Surface state，无旧notice；旧state.message仍持久显示。notice/参数/props不进入通知。

## 1.1 分离投递进程

宿主选择 `record_pending_without_adapter = true` 后，web 在动作事务内记录 pending。队列由宿主管理，提交后通知 worker；worker 用当前身份重新授权再投递，缺失 adapter 时保留 pending。默认路径仍为 skipped。未装配 adapter 的 web 页面不显示重试按钮，失败后由 worker 显式重试。挂载控制器没有入队钩子，宿主定期扫描 pending。独立 demo 默认使用同步离线回调，`DEMO_DELIVERY=worker` 演示双进程路径；持久化聊天和本地回执在同一事务内提交。
