#!/usr/bin/env node
/**
 * PreToolUse hook（用户级通用）：环境配置文件（application*.yml）编辑前确认。
 *
 * 业务背景：各项目的 application*.yml 通常包含真实数据源等敏感配置，敏感配置修改前
 * 应由用户确认。本 hook 把该约定固化为机制：命中目标文件名时返回 ZCode 原生的
 * permissionDecision=ask，由用户当场决定是否放行；未命中时静默放行，不给普通编辑
 * 增加确认负担。
 *
 * ZCode 契约（与 Claude Code / Codex 的差异）：
 * 1. 入参为 snake_case 的 tool_name / tool_input；路径字段兼容 file_path、filePath、path；
 * 2. 写工具为 Edit / Write / ApplyPatch，不存在 MultiEdit；
 * 3. PreToolUse 的 permissionDecision 支持 allow / ask / deny，因此用 ask 表达“需用户确认”；
 * 4. 输入无法解析或脚本异常时 exit 0 放行，不阻塞正常编辑。
 */
const fs = require('fs');

// 读取 hook 入参：stdin 为一次 JSON；读取或解析失败时无法判断目标，按契约放行并留痕
let raw = '';
try {
  raw = fs.readFileSync(0, 'utf8');
} catch (e) {
  process.stderr.write('[guard-config-edit] skip=stdin_unreadable reason=hook 输入不可读\n');
  process.exit(0);
}
let payload = null;
try {
  payload = JSON.parse(raw);
} catch (e) {
  process.stderr.write('[guard-config-edit] skip=invalid_json reason=hook 入参不是合法 JSON\n');
  process.exit(0);
}

// tool_input 可能是对象（Edit/Write）或补丁文本（ApplyPatch），两种形态都要能取到路径
const toolInput = (payload && payload.tool_input) || {};
const targets = []; // 候选文件路径；最终按文件名匹配 application*.yml

// 递归收集路径：ZCode 的 Edit/Write 用 file_path/filePath，ApplyPatch 可能放在 operation 等嵌套结构
function collectPaths(value, depth) {
  if (!value || typeof value !== 'object' || depth > 3) return;
  for (const key of ['file_path', 'filePath', 'path', 'target_path', 'filename']) {
    if (typeof value[key] === 'string') targets.push(value[key]);
  }
  for (const key of ['operation', 'operations', 'files', 'edits']) {
    const child = value[key];
    if (Array.isArray(child)) child.forEach((item) => collectPaths(item, depth + 1));
    else collectPaths(child, depth + 1);
  }
}
collectPaths(toolInput, 0);

// ApplyPatch 以补丁文本传入时，按标准补丁头提取路径；无该形态则 targets 仍来自对象字段
const patchText = typeof toolInput === 'string' ? toolInput
  : typeof toolInput.patch === 'string' ? toolInput.patch
  : typeof toolInput.patchText === 'string' ? toolInput.patchText
  : '';
for (const line of patchText.split(/\r?\n/)) {
  const match = line.match(/^\*\*\* (?:Add File|Update File|Delete File|Move to): (.+)$/);
  if (match) targets.push(match[1]);
}

const fileNames = targets.map((filePath) => filePath.replace(/\\/g, '/').split('/').pop() || '');
const matched = fileNames.find((fileName) => /^application.*\.ya?ml$/i.test(fileName));

// 命中敏感配置文件名时请求用户确认；未命中属于正常编辑路径，保持静默放行
if (matched) {
  process.stdout.write(JSON.stringify({
    hookSpecificOutput: {
      hookEventName: 'PreToolUse',
      permissionDecision: 'ask',
      permissionDecisionReason: `目标文件 ${matched} 属于环境配置文件，可能包含数据源等敏感配置；请确认本次改动的字段与范围后再放行。`,
    },
  }) + '\n');
}
process.exit(0);