<template>
  <div class="domain-page" :class="{ 'high-erosion': erosion >= 70, 'ending': isEnded }">
    <!-- 顶部状态条 -->
    <header class="dom-topbar">
      <button type="button" class="dom-back" @click="leave">← 返回据点</button>
      <div class="dom-title">
        <span class="dom-tag">鬼域 · 调查中</span>
        <h1>{{ ins.title || '未命名鬼域' }}</h1>
        <span class="dom-sub">{{ ins.location }} · 危险 {{ ins.riskLevel }}</span>
      </div>
      <div class="dom-meters">
        <div class="meter">
          <span class="meter-label">侵蚀</span>
          <div class="meter-bar"><div class="meter-fill ero" :style="{ width: erosion + '%' }"></div></div>
          <b :class="'ero-txt-' + eroLevel">{{ erosion }}%</b>
        </div>
        <div class="meter mini">
          <span class="meter-label">锚点</span><b class="anchor-count">{{ anchors }}</b>
        </div>
        <div class="meter mini">
          <span class="meter-label">鬼域等级</span><b>{{ ins.domainLevel || 1 }}</b>
        </div>
        <div class="meter mini">
          <span class="meter-label">污染全域</span><b>Lv.{{ worldLevel }}</b>
        </div>
      </div>
    </header>

    <p v-if="notice" class="dom-notice" :class="{ danger: notice.includes('侵蚀') || notice.includes('⚠') }">{{ notice }}</p>

    <div class="dom-body">
      <!-- 左：图形化场景地图 -->
      <section class="dom-map-wrap">
        <div class="dom-section-title">鬼域结构图 <span class="dom-hint">点击相邻且已探明的节点移动</span></div>
        <div class="dom-map">
          <svg class="dom-map-svg" :viewBox="`0 0 ${mapW} ${mapH}`" preserveAspectRatio="xMidYMid meet">
            <line
              v-for="(e, i) in edges" :key="'e' + i"
              :x1="e.x1" :y1="e.y1" :x2="e.x2" :y2="e.y2"
              :class="['dom-edge', { lit: e.lit }]"
            />
            <g
              v-for="s in scenes" :key="s.id"
              :transform="`translate(${nodeX(s.x)}, ${nodeY(s.y)})`"
              class="dom-node" :class="nodeClass(s)"
              @click="onNodeClick(s)"
            >
              <circle r="26" :class="'node-circle rt-' + s.type" />
              <circle v-if="s.current" r="32" class="node-pulse" />
              <text class="node-icon" y="-2">{{ s.icon }}</text>
              <text class="node-name" y="14">{{ s.name }}</text>
            </g>
          </svg>
        </div>

        <!-- 当前场景详情 -->
        <div v-if="currentScene" class="dom-scene-info">
          <div class="scene-head">
            <h2>{{ currentScene.name }}</h2>
            <span class="scene-type">{{ typeLabel(currentScene.type) }}</span>
          </div>
          <p class="scene-desc">{{ currentScene.desc }}</p>
          <div class="scene-actions">
            <button type="button" class="gx-btn gx-btn-primary" :disabled="busy || currentScene.searched || isEnded"
              @click="doAction('search')">
              {{ currentScene.searched ? '已搜查' : '搜查此处线索' }}
            </button>
            <span v-if="currentScene.type === 'danger'" class="scene-warn">⚠ 高危区域：未破译规则前进入将持续受侵蚀</span>
            <span v-if="currentScene.type === 'trade'" class="scene-warn">此处可触发隐藏交易</span>
          </div>
        </div>
      </section>

      <!-- 右：线索板 + 推理 + 分支 -->
      <aside class="dom-side">
        <!-- 线索板 -->
        <section class="side-panel">
          <div class="dom-section-title">线索板 <span class="dom-hint">{{ clues.length }} 条已收集</span></div>
          <p v-if="!clues.length" class="dom-empty">尚未发现任何线索。搜查场景以收集纸条、录音与痕迹。</p>
          <ul v-else class="clue-list">
            <li v-for="c in clues" :key="c.id" class="clue-item" :class="{ key: c.keyClue === 1 }">
              <span class="clue-kind">{{ c.kind }}</span>
              <strong>{{ c.title }}</strong>
              <p>{{ c.content }}</p>
            </li>
          </ul>
        </section>

        <!-- 事件日志 -->
        <section class="side-panel event-panel">
          <div class="dom-section-title">行动记录</div>
          <ul class="event-list">
            <li v-for="(e, i) in events" :key="i">{{ e }}</li>
          </ul>
        </section>

        <!-- 推理杀人规则 -->
        <section v-if="!isEnded" class="side-panel deduce-panel">
          <div class="dom-section-title">推理杀人规则
            <span class="dom-hint" v-if="state.deduced">已破译</span>
            <span class="dom-hint" v-else>选一条你相信的规则</span>
          </div>
          <div v-if="state.deduced" class="deduced-ok">✓ 规则已破译，收容窗口已开启。</div>
          <div v-else class="deduce-options">
            <button
              v-for="(opt, i) in ruleOptions" :key="i"
              type="button" class="deduce-opt" :disabled="busy"
              @click="doAction('deduce', { choice: i })"
            >{{ String.fromCharCode(65 + i) }}. {{ opt }}</button>
            <p class="deduce-note">推理错误将惊动诡异，侵蚀 +12。线索可能互相矛盾——官方卷宗也未必可信。</p>
          </div>
        </section>

        <!-- 分支结局 -->
        <section v-if="!isEnded" class="side-panel branch-panel">
          <div class="dom-section-title">抉择 <span class="dom-hint">决定如何结束这次调查</span></div>
          <div class="branch-grid">
            <button type="button" class="branch-btn b-evac" :disabled="busy" @click="confirmBranch('evacuate')">
              <b>安全撤离</b><span>避开规则离开 · 少量奖励</span>
            </button>
            <button type="button" class="branch-btn b-contain" :disabled="busy || !state.deduced" @click="confirmBranch('contain')">
              <b>收容诡物</b><span>{{ state.deduced ? '利用制衡完成封印 · 高回报' : '需先破译规则' }}</span>
            </button>
            <button type="button" class="branch-btn b-trade" :disabled="busy || state.traded || anchors < 1" @click="confirmBranch('trade')">
              <b>诡异交易</b><span>{{ state.traded ? '本次已交易' : (anchors < 1 ? '需要锚点' : '以锚点换力量 · 极高反噬') }}</span>
            </button>
            <button type="button" class="branch-btn b-rewind" :disabled="busy || anchors < 1" @click="doAction('rewind')">
              <b>意识回溯</b><span>{{ anchors > 0 ? '耗 1 锚点 · 侵蚀回落' : '无可用锚点' }}</span>
            </button>
          </div>
        </section>
      </aside>
    </div>

    <!-- 结局弹层 -->
    <div v-if="isEnded" class="gx-overlay ending-overlay">
      <div class="gx-modal ending-modal">
        <div class="ending-stamp" :class="'stamp-' + ins.status">{{ ins.status }}</div>
        <h3>调查结算</h3>
        <p class="ending-note">{{ ins.outcomeNote }}</p>
        <div class="ending-stats">
          <div><span>本局侵蚀</span><b>+{{ ins.erosionGain || 0 }}%</b></div>
          <div><span>收集线索</span><b>{{ clues.length }}</b></div>
          <div><span>消耗回合</span><b>{{ ins.timer || 0 }}</b></div>
        </div>
        <div v-if="ins.status !== '收容成功'" class="ending-rule">真实规则：{{ ins.trueRule }}</div>
        <div class="gx-modal-actions">
          <button type="button" class="gx-btn gx-btn-primary" @click="leave">返回据点</button>
        </div>
      </div>
    </div>

    <!-- 分支二次确认 -->
    <div v-if="pendingBranch" class="gx-overlay" @click.self="pendingBranch = null">
      <div class="gx-modal confirm-modal">
        <h3>确认抉择</h3>
        <p class="confirm-text">{{ branchHint(pendingBranch) }}</p>
        <div class="gx-modal-actions">
          <button type="button" class="gx-btn" @click="pendingBranch = null">再想想</button>
          <button type="button" class="gx-btn gx-btn-primary" @click="execBranch">确认</button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed, ref } from 'vue'
import { useToast } from '../composables/useToast'
import {
  gxDomainView, gxDomainMove, gxDomainSearch, gxDomainDeduce,
  gxDomainRewind, gxDomainTrade, gxDomainContain, gxDomainEvacuate, gxDomainSurrender
} from '../api/gx'

const props = defineProps({ username: { type: String, required: true }, instanceId: { type: [Number, String], required: true } })
const emit = defineEmits(['back'])
const { showToast } = useToast()

const data = ref({ instance: {}, scenes: [], clues: [], state: {}, balance: {}, erosion: 0, anchors: 0, worldLevel: 1 })
const notice = ref('')
const busy = ref(false)
const pending = ref(null)
const pendingAction = ref(null)

const ins = computed(() => data.value.instance || {})
const scenes = computed(() => data.value.scenes || [])
const clues = computed(() => data.value.clues || [])
const state = computed(() => data.value.state || {})
const erosion = computed(() => data.value.erosion || 0)
const anchors = computed(() => data.value.anchors || 0)
const worldLevel = computed(() => data.value.worldLevel || 1)
const events = computed(() => (state.value.events || []).slice(-12).reverse())
const ruleOptions = computed(() => state.value.ruleOptions || [])
const eroLevel = computed(() => erosion.value >= 70 ? 'high' : erosion.value >= 45 ? 'mid' : 'low')
const isEnded = computed(() => ins.value.status && ins.value.status !== '进行中')
const currentScene = computed(() => scenes.value.find(s => s.current) || null)

// 地图布局参数
const COLS = 3, GAP_X = 150, GAP_Y = 120, PAD = 60
const mapW = computed(() => PAD * 2 + (COLS - 1) * GAP_X)
const mapH = computed(() => {
  const maxY = scenes.value.reduce((m, s) => Math.max(m, s.y || 0), 0)
  return PAD * 2 + maxY * GAP_Y
})
const nodeX = (x) => PAD + x * GAP_X
const nodeY = (y) => PAD + y * GAP_Y

// 相邻边（曼哈顿距离 1，且两端都已揭示）
const edges = computed(() => {
  const out = []
  const byXY = {}
  scenes.value.forEach(s => { byXY[s.x + ',' + s.y] = s })
  scenes.value.forEach(s => {
    [[1, 0], [0, 1]].forEach(([dx, dy]) => {
      const t = byXY[(s.x + dx) + ',' + (s.y + dy)]
      if (t && s.revealed && t.revealed) {
        out.push({ x1: nodeX(s.x), y1: nodeY(s.y), x2: nodeX(t.x), y2: nodeY(t.y),
          lit: s.current || t.current })
      }
    })
  })
  return out
})

function nodeClass(s) {
  return {
    unrevealed: !s.revealed,
    current: s.current,
    visited: s.visited && !s.current,
    'type-relic': s.type === 'relic' && s.revealed,
    'type-exit': s.type === 'exit' && s.revealed
  }
}
function typeLabel(t) {
  return ({ entrance: '入口', normal: '常规区域', danger: '高危区域', trade: '交易点', relic: '诡物封存处', exit: '撤离通道' })[t] || '未知'
}

async function refresh() {
  try {
    data.value = await gxDomainView(props.username, props.instanceId)
  } catch (e) { showToast(e.message) }
}

async function doAction(action, extra = {}) {
  if (busy.value) return
  busy.value = true
  try {
    let res
    if (action === 'search') res = await gxDomainSearch(props.username, props.instanceId)
    else if (action === 'deduce') res = await gxDomainDeduce(props.username, props.instanceId, extra.choice)
    else if (action === 'rewind') res = await gxDomainRewind(props.username, props.instanceId)
    else if (action === 'trade') res = await gxDomainTrade(props.username, props.instanceId)
    else if (action === 'evacuate') res = await gxDomainEvacuate(props.username, props.instanceId)
    else if (action === 'contain') res = await gxDomainContain(props.username, props.instanceId)
    else if (action === 'surrender') res = await gxDomainSurrender(props.username, props.instanceId)
    data.value = res
    notice.value = res.notice || ''
    if (isEnded.value) showToast('调查已结算：' + ins.value.status)
  } catch (e) { showToast(e.message) } finally { busy.value = false }
}

function onNodeClick(s) {
  if (isEnded.value || busy.value) return
  if (!s.revealed) { showToast('该区域尚未探明'); return }
  if (s.current) return
  const cur = currentScene.value
  if (!cur) return
  if (Math.abs(cur.x - s.x) + Math.abs(cur.y - s.y) !== 1) {
    showToast('只能移动到相邻区域')
    return
  }
  runMove(s.id)
}

async function runMove(toScene) {
  busy.value = true
  try {
    const res = await gxDomainMove(props.username, props.instanceId, toScene)
    data.value = res
    notice.value = res.notice || ''
    if (isEnded.value) showToast('调查已结算：' + ins.value.status)
  } catch (e) { showToast(e.message) } finally { busy.value = false }
}

const pendingBranch = ref(null)
function confirmBranch(action) { pendingBranch.value = action }
function branchHint(action) {
  return ({
    evacuate: '直接离开鬼域，放弃收容。获得少量档案奖励，侵蚀小幅上升。',
    contain: '利用已破译的规则与诡物制衡完成封印，获得诡币与诡物，但仍有侵蚀代价。',
    trade: '与隐藏的诡异交易：消耗 1 枚意识锚点换取力量，侵蚀将大幅反噬。'
  })[action] || ''
}
function execBranch() {
  const a = pendingBranch.value
  pendingBranch.value = null
  doAction(a)
}

function leave() { emit('back') }

refresh()
</script>

<style scoped>
.domain-page { min-height: 100vh; background: linear-gradient(180deg, #101214 0%, #0c0e10 100%); color: var(--text); padding-bottom: 40px; }
.domain-page.high-erosion { animation: dom-breathe 8s ease-in-out infinite; }
@keyframes dom-breathe { 0%,100% { filter: none; } 50% { filter: contrast(.98) blur(.2px); } }

/* 顶栏 */
.dom-topbar { display: flex; align-items: center; gap: 20px; padding: 14px 24px; border-bottom: 1px solid var(--border); flex-wrap: wrap; }
.dom-back { padding: 5px 12px; border: 1px solid var(--border); border-radius: 2px; background: transparent; color: var(--text-dim); font-family: inherit; font-size: 12px; cursor: pointer; }
.dom-back:hover { color: var(--text); border-color: var(--primary); }
.dom-title { display: flex; flex-direction: column; gap: 3px; }
.dom-title h1 { font-size: 17px; font-weight: 600; letter-spacing: 2px; }
.dom-tag { font-size: 10px; letter-spacing: 2px; color: var(--blood-soft); }
.dom-sub { font-size: 11px; color: var(--text-dim); }
.dom-meters { margin-left: auto; display: flex; align-items: center; gap: 18px; flex-wrap: wrap; }
.meter { display: flex; align-items: center; gap: 8px; font-size: 11px; }
.meter-label { color: var(--text-dim); letter-spacing: 1px; }
.meter-bar { width: 110px; height: 4px; background: rgba(255,255,255,.05); border-radius: 2px; overflow: hidden; }
.meter-fill { height: 100%; transition: width .5s ease; }
.meter-fill.ero { background: var(--blood); }
.meter b { font-weight: 600; }
.ero-txt-high { color: #c04552; }
.ero-txt-mid { color: var(--risk-b); }
.ero-txt-low { color: var(--text-soft); }
.meter.mini b { color: var(--text); }
.anchor-count { color: var(--cool-soft) !important; }

.dom-notice { margin: 10px 24px 0; padding: 8px 14px; border: 1px solid var(--border); border-left: 2px solid var(--primary); font-size: 12px; color: var(--text-soft); background: rgba(255,255,255,.02); }
.dom-notice.danger { border-left-color: var(--blood); color: var(--blood-soft); }

.dom-body { display: grid; grid-template-columns: 1.3fr 1fr; gap: 16px; padding: 16px 24px; max-width: 1400px; margin: 0 auto; }
@media (max-width: 980px) { .dom-body { grid-template-columns: 1fr; } }

.dom-section-title { font-size: 12px; letter-spacing: 2px; color: var(--text); padding-bottom: 9px; border-bottom: 1px solid var(--border); margin-bottom: 12px; }
.dom-hint { font-size: 10px; letter-spacing: .5px; color: var(--text-dim); font-weight: 400; margin-left: 8px; }

/* 地图 */
.dom-map-wrap { min-width: 0; }
.dom-map { background: radial-gradient(circle at 50% 40%, #16191c, #0d0f11); border: 1px solid var(--border); border-radius: 3px; padding: 10px; overflow: auto; }
.dom-map-svg { width: 100%; height: auto; display: block; }
.dom-edge { stroke: rgba(150,162,170,.18); stroke-width: 1.5; stroke-dasharray: 4 4; }
.dom-edge.lit { stroke: rgba(143,53,64,.6); stroke-dasharray: none; }
.dom-node { cursor: pointer; }
.dom-node.unrevealed { cursor: default; opacity: .45; }
.node-circle { fill: #1c2024; stroke: var(--border-strong); stroke-width: 1; }
.node-pulse { fill: none; stroke: var(--blood-soft); stroke-width: 1; opacity: .7; animation: node-pulse 3s ease-in-out infinite; }
@keyframes node-pulse { 0%,100% { opacity: .15; r: 30; } 50% { opacity: .55; r: 34; } }
.dom-node.current .node-circle { stroke: var(--blood-soft); stroke-width: 2; fill: #262024; }
.dom-node.visited:not(.current) .node-circle { stroke: var(--primary); }
.dom-node.type-relic .node-circle { stroke: rgba(182,162,94,.6); }
.dom-node.type-exit .node-circle { stroke: rgba(111,143,121,.6); }
.node-icon { text-anchor: middle; font-size: 16px; fill: var(--text-soft); }
.node-name { text-anchor: middle; font-size: 9px; fill: var(--text-dim); letter-spacing: .5px; }
.dom-node.current .node-name { fill: var(--text); }

/* 当前场景详情 */
.dom-scene-info { margin-top: 14px; padding: 16px; background: var(--card); border: 1px solid var(--border); border-radius: 3px; }
.scene-head { display: flex; align-items: center; gap: 10px; }
.scene-head h2 { font-size: 15px; font-weight: 600; }
.scene-type { font-size: 10px; color: var(--text-dim); border: 1px solid var(--border); padding: 2px 7px; border-radius: 2px; }
.scene-desc { margin-top: 10px; font-size: 12px; line-height: 1.8; color: var(--text-soft); }
.scene-actions { margin-top: 14px; display: flex; align-items: center; gap: 12px; flex-wrap: wrap; }
.scene-warn { font-size: 11px; color: var(--blood-soft); }

/* 侧栏 */
.dom-side { display: flex; flex-direction: column; gap: 14px; min-width: 0; }
.side-panel { padding: 14px 16px; background: var(--card); border: 1px solid var(--border); border-radius: 3px; }
.dom-empty { font-size: 11px; color: var(--text-dim); line-height: 1.7; padding: 8px 0; }
.clue-list { list-style: none; display: flex; flex-direction: column; gap: 8px; }
.clue-item { padding: 9px 11px; border: 1px solid var(--border); border-left: 2px solid var(--primary); background: rgba(0,0,0,.15); }
.clue-item.key { border-left-color: var(--blood-soft); }
.clue-kind { font-size: 9px; letter-spacing: 1px; color: var(--text-dim); border: 1px solid var(--border); padding: 1px 5px; margin-right: 7px; }
.clue-item strong { font-size: 12px; color: var(--text); }
.clue-item p { font-size: 11px; color: var(--text-soft); margin-top: 5px; line-height: 1.6; }
.event-list { list-style: none; display: flex; flex-direction: column; gap: 5px; max-height: 150px; overflow-y: auto; }
.event-list li { font-size: 11px; color: var(--text-dim); line-height: 1.5; padding-left: 10px; position: relative; }
.event-list li::before { content: "·"; position: absolute; left: 0; color: var(--primary); }

.deduced-ok { font-size: 12px; color: var(--success); padding: 8px 0; }
.deduce-options { display: flex; flex-direction: column; gap: 7px; }
.deduce-opt { text-align: left; padding: 9px 11px; border: 1px solid var(--border); border-radius: 2px; background: rgba(255,255,255,.02); color: var(--text-soft); font-family: inherit; font-size: 12px; line-height: 1.5; cursor: pointer; }
.deduce-opt:hover:not(:disabled) { border-color: var(--primary); color: var(--text); background: rgba(255,255,255,.05); }
.deduce-opt:disabled { opacity: .5; cursor: not-allowed; }
.deduce-note { font-size: 10px; color: var(--text-dim); line-height: 1.6; margin-top: 4px; }

.branch-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; }
.branch-btn { display: flex; flex-direction: column; gap: 4px; padding: 10px 12px; border: 1px solid var(--border); border-radius: 2px; background: rgba(255,255,255,.02); text-align: left; font-family: inherit; cursor: pointer; }
.branch-btn:hover:not(:disabled) { background: rgba(255,255,255,.05); }
.branch-btn:disabled { opacity: .4; cursor: not-allowed; }
.branch-btn b { font-size: 12px; font-weight: 600; }
.branch-btn span { font-size: 10px; color: var(--text-dim); }
.b-contain b { color: var(--success); }
.b-trade b { color: var(--blood-soft); }
.b-rewind b { color: var(--cool-soft); }

/* 结局弹层 */
.ending-overlay { z-index: 60; }
.ending-modal { position: relative; text-align: center; }
.ending-stamp { display: inline-block; padding: 4px 16px; border: 2px solid var(--blood); color: var(--blood-soft); font-size: 18px; letter-spacing: 6px; transform: rotate(-6deg); margin-bottom: 12px; }
.stamp-收容成功 { border-color: var(--success); color: var(--success); }
.stamp-撤离 { border-color: var(--primary); color: var(--text-soft); }
.ending-note { font-size: 13px; color: var(--text-soft); line-height: 1.7; }
.ending-stats { display: flex; justify-content: center; gap: 28px; margin: 20px 0; }
.ending-stats div { display: flex; flex-direction: column; gap: 4px; }
.ending-stats span { font-size: 10px; color: var(--text-dim); letter-spacing: 1px; }
.ending-stats b { font-size: 16px; }
.ending-rule { font-size: 11px; color: var(--text-dim); border-top: 1px solid var(--border); padding-top: 12px; }
.confirm-text { font-size: 13px; color: var(--text-soft); line-height: 1.7; }
@media (prefers-reduced-motion: reduce) { .domain-page.high-erosion, .node-pulse { animation: none; } }
</style>
