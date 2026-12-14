<template>
  <div class="gx-page mission-page">
    <SectNav active="mission" :username="username" @nav="k => emit('nav', k)" @logout="emit('logout')" />

    <header class="gx-hero">
      <div>
        <h1>委托</h1>
        <p>调查与收容委托列表 —— 核对危险等级与风险备注后接取</p>
      </div>
    </header>

    <!-- 风险等级筛选：扁平小标签 -->
    <div class="risk-filter">
      <span class="filter-label">危险等级</span>
      <button
        v-for="r in risks"
        :key="r"
        type="button"
        class="risk-tag"
        :class="['lv-' + r, { on: activeRisk === r }]"
        @click="switchRisk(r)"
      >{{ r }} <small>{{ riskCounts[r] ?? 0 }}</small></button>
      <button type="button" class="risk-tag" :class="{ on: activeRisk === '' }" @click="switchRisk('')">全部</button>
    </div>

    <!-- 委托列表 -->
    <div class="gx-grid">
      <p v-if="error" class="gx-empty">{{ error }}</p>
      <p v-else-if="!loading && !list.length" class="gx-empty">此等级暂无委托</p>
      <div v-else v-for="c in list" :key="c.id" class="gx-card mission-card">
        <div class="mission-head">
          <span class="gx-badge gx-risk" :class="'gx-risk-' + c.riskLevel">{{ c.riskLevel }}</span>
          <h3>{{ c.title }}</h3>
        </div>
        <dl class="mission-desc">
          <dt>事发地点</dt><dd>{{ c.location }}</dd>
          <dt>简　报</dt><dd>{{ c.briefing }}</dd>
          <dt>侵蚀预估</dt><dd :class="'er-' + c.erosionRisk">{{ c.erosionRisk }}</dd>
        </dl>
        <p v-if="c.riskNotes" class="mission-risknote">风险备注：{{ c.riskNotes }}</p>
        <div class="mission-reward">报酬 <b>{{ c.rewardCoins }}</b> 诡币</div>
        <div class="mission-actions">
          <button type="button" class="gx-btn gx-btn-sm" @click="openDossier(c)">查看卷宗</button>
          <button
            v-if="!isOngoing(c.id)"
            type="button" class="gx-btn gx-btn-primary gx-btn-sm"
            :disabled="busyId === c.id" @click="doAccept(c)"
          >{{ busyId === c.id ? '接取中…' : '接取委托' }}</button>
          <template v-else>
            <button
              v-if="!hasInstance(c.id)"
              type="button" class="gx-btn gx-btn-primary gx-btn-sm"
              :disabled="busyId === c.id" @click="doEnter(c)"
            >{{ busyId === c.id ? '进入中…' : '进入鬼域' }}</button>
            <button
              v-else type="button" class="gx-btn gx-btn-primary gx-btn-sm"
              :disabled="busyId === c.id" @click="resumeDomain(c)"
            >继续调查</button>
            <button type="button" class="gx-btn gx-btn-danger gx-btn-sm" @click="openFinish(c)">放弃委托</button>
          </template>
        </div>
      </div>
    </div>

    <!-- 历史任务记录：折叠区 -->
    <details class="gx-fold history-fold">
      <summary>历史任务记录 <span class="fold-count">{{ history.length }}</span></summary>
      <div class="fold-body">
        <p v-if="!history.length" class="gx-empty">暂无任务记录</p>
        <ul v-else class="history-list">
          <li v-for="h in history" :key="h.id" class="history-row" :class="{ 'stained': h.outcome === '沦陷' }">
            <span class="history-outcome" :class="'out-' + h.outcome">{{ h.outcome }}</span>
            <div class="history-info">
              <strong>{{ h.title }}</strong>
              <span class="history-sub">{{ h.location }} · 危险等级 {{ h.riskLevel }}</span>
            </div>
            <span class="history-time">{{ fmtTime(h.finishTime || h.createTime) }}</span>
          </li>
        </ul>
      </div>
    </details>

    <!-- 卷宗详情弹层 -->
    <div v-if="dossier" class="gx-overlay" @click.self="dossier = null">
      <div class="gx-modal">
        <button class="gx-modal-close" @click="dossier = null">×</button>
        <h3>{{ dossier.title }} · 卷宗</h3>
        <dl class="gx-desc">
          <dt>事发地点</dt><dd>{{ dossier.location }}</dd>
          <dt>危险等级</dt><dd><span class="gx-badge gx-risk" :class="'gx-risk-' + dossier.riskLevel">{{ dossier.riskLevel }}</span></dd>
          <dt>侵蚀风险</dt><dd>{{ dossier.erosionRisk }}</dd>
          <dt>风险备注</dt><dd>{{ dossier.riskNotes || '无' }}</dd>
          <dt>简　报</dt><dd>{{ dossier.briefing }}</dd>
        </dl>
        <div class="gx-content">{{ dossier.dossier || '（卷宗尚未解密）' }}</div>
        <div class="gx-modal-actions"><button type="button" class="gx-btn" @click="dossier = null">关闭</button></div>
      </div>
    </div>

    <!-- 结束委托弹层 -->
    <div v-if="finishTarget" class="gx-overlay" @click.self="finishTarget = null">
      <div class="gx-modal">
        <button class="gx-modal-close" @click="finishTarget = null">×</button>
        <h3>记录委托结局</h3>
        <p style="color:var(--text-soft);margin-bottom:12px">{{ finishTarget.title }}</p>
        <p class="finish-hint">结局将结算侵蚀进度与诡币报酬，请如实记录。</p>
        <div class="finish-options">
          <button type="button" class="finish-opt ok" @click="doFinish('收容成功')">
            <b>收容成功</b><span>获得报酬 · 侵蚀小幅上升</span>
          </button>
          <button type="button" class="finish-opt mid" @click="doFinish('撤离')">
            <b>撤离</b><span>无报酬 · 侵蚀微增</span>
          </button>
          <button type="button" class="finish-opt bad" @click="doFinish('沦陷')">
            <b>沦陷</b><span>侵蚀大幅上升 · 无报酬</span>
          </button>
        </div>
        <div class="gx-modal-actions"><button type="button" class="gx-btn" @click="finishTarget = null">取消</button></div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { inject, onMounted, ref } from 'vue'
import SectNav from './SectNav.vue'
import { useToast } from '../composables/useToast'
import {
  gxCommissions, gxRiskCounts, gxCommissionDetail,
  gxAcceptCommission, gxFinishCommission, gxCommissionHistory,
  gxDomainEnter, gxDomainHistory
} from '../api/gx'

const props = defineProps({ username: { type: String, required: true } })
const emit = defineEmits(['nav', 'logout'])
const { showToast } = useToast()
const enterDomain = inject('enterDomain', () => {})

const risks = ['D', 'C', 'B', 'A', 'S']
const activeRisk = ref('')
const riskCounts = ref({})
const list = ref([])
const ongoingIds = ref([])
const history = ref([])
const dossier = ref(null)
const finishTarget = ref(null)
const busyId = ref(null)
const loading = ref(false)
const error = ref('')
// 进行中的副本实例：commissionId -> instanceId
const activeInstances = ref({})

function isOngoing(id) { return ongoingIds.value.includes(id) }
function hasInstance(id) { return !!activeInstances.value[id] }
function fmtTime(t) { return t ? String(t).replace('T', ' ').slice(0, 16) : '' }

async function loadRiskCounts() {
  try { riskCounts.value = await gxRiskCounts() } catch { /* ignore */ }
}
async function loadList() {
  loading.value = true
  error.value = ''
  try {
    const data = await gxCommissions({ username: props.username, risk: activeRisk.value })
    list.value = data.list || []
    ongoingIds.value = data.ongoingIds || []
  } catch (e) { error.value = e.message } finally { loading.value = false }
}
async function loadHistory() {
  try { history.value = await gxCommissionHistory(props.username) } catch { history.value = [] }
}
async function loadInstances() {
  try {
    const list = await gxDomainHistory(props.username)
    const map = {}
    ;(list || []).filter(i => i.status === '进行中').forEach(i => { map[i.commissionId] = i.id })
    activeInstances.value = map
  } catch { activeInstances.value = {} }
}
function switchRisk(r) { activeRisk.value = r; loadList() }

async function openDossier(c) {
  try { dossier.value = await gxCommissionDetail(c.id) } catch (e) { showToast(e.message) }
}
async function doAccept(c) {
  busyId.value = c.id
  try {
    await gxAcceptCommission(props.username, c.id)
    showToast(`已接取「${c.title}」`)
    await Promise.all([loadList(), loadHistory(), loadInstances()])
  } catch (e) { showToast(e.message) } finally { busyId.value = null }
}
async function doEnter(c) {
  busyId.value = c.id
  try {
    const res = await gxDomainEnter(props.username, c.id)
    const id = res.instance && res.instance.id
    showToast('已进入鬼域，谨慎探索')
    if (id) enterDomain(id)
  } catch (e) { showToast(e.message) } finally { busyId.value = null }
}
function resumeDomain(c) {
  const id = activeInstances.value[c.id]
  if (id) enterDomain(id)
  else showToast('未找到进行中的副本')
}
function openFinish(c) { finishTarget.value = c }
async function doFinish(outcome) {
  const c = finishTarget.value
  busyId.value = c.id
  try {
    const res = await gxFinishCommission(props.username, c.id, outcome)
    showToast(`结局：${outcome} · 侵蚀 ${res.erosionDelta >= 0 ? '+' : ''}${res.erosionDelta}%`)
    finishTarget.value = null
    await Promise.all([loadList(), loadHistory(), loadInstances()])
  } catch (e) { showToast(e.message) } finally { busyId.value = null }
}

onMounted(() => { loadRiskCounts(); loadList(); loadHistory(); loadInstances() })
</script>

<style scoped>
.mission-page { background: linear-gradient(180deg, #15171a 0%, #131517 100%); min-height: calc(100vh - 48px); }

/* 扁平等级筛选标签 */
.risk-filter { display: flex; align-items: center; gap: 7px; flex-wrap: wrap; margin: 16px 0 18px; }
.filter-label { font-size: 11px; letter-spacing: 2px; color: var(--text-dim); margin-right: 6px; }
.risk-tag {
  padding: 4px 11px;
  border: 1px solid var(--border);
  border-radius: 2px;
  background: transparent;
  font-family: inherit;
  font-size: 12px;
  letter-spacing: .5px;
  color: var(--text-dim);
  cursor: pointer;
  transition: color .25s ease, border-color .25s ease, background .25s ease;
}
.risk-tag small { font-size: 10px; opacity: .65; margin-left: 3px; }
.risk-tag.on { background: rgba(255, 255, 255, .05); color: var(--text); border-color: var(--border-strong); }
.risk-tag.lv-D.on { color: var(--risk-d); border-color: rgba(127,156,134,.5); }
.risk-tag.lv-C.on { color: var(--risk-c); border-color: rgba(182,162,94,.5); }
.risk-tag.lv-B.on { color: var(--risk-b); border-color: rgba(189,138,86,.5); }
.risk-tag.lv-A.on { color: var(--risk-a); border-color: rgba(162,74,79,.6); }
.risk-tag.lv-S.on { color: #b25c66; border-color: rgba(125,43,53,.8); }

/* 委托卡片：半透明底板 + 细分割线 + 信息分行 */
.mission-card { display: flex; flex-direction: column; }
.mission-head { display: flex; align-items: center; gap: 9px; padding-bottom: 11px; border-bottom: 1px solid var(--border); }
.mission-head h3 { font-size: 13px; color: var(--text); font-weight: 600; flex: 1; }
.mission-desc { display: grid; grid-template-columns: 60px 1fr; gap: 7px 10px; font-size: 12px; margin-top: 12px; line-height: 1.5; }
.mission-desc dt { color: var(--text-dim); }
.mission-desc dd { color: var(--text-soft); }
.mission-desc dd.er-低 { color: var(--text-soft); }
.mission-desc dd.er-中 { color: var(--risk-c); }
.mission-desc dd.er-高 { color: var(--risk-b); }
.mission-desc dd.er-极高 { color: var(--blood-soft); }
.mission-risknote { margin-top: 11px; font-size: 11px; color: var(--blood-soft); line-height: 1.5; padding-left: 9px; border-left: 2px solid var(--blood); }
.mission-reward { margin-top: 11px; padding-top: 10px; border-top: 1px solid var(--border); font-size: 12px; color: var(--text-dim); }
.mission-reward b { color: var(--text); font-weight: 600; }
.mission-actions { display: flex; gap: 7px; margin-top: 12px; flex-wrap: wrap; }

/* 历史记录 */
.history-list { list-style: none; display: flex; flex-direction: column; }
.history-row {
  display: flex; align-items: center; gap: 14px;
  padding: 9px 10px; border-bottom: 1px solid var(--border);
}
.history-row:last-child { border-bottom: none; }
.history-outcome { min-width: 52px; text-align: center; padding: 2px 7px; border: 1px solid var(--border); border-radius: 2px; font-size: 11px; flex-shrink: 0; }
.out-收容成功 { color: var(--success); border-color: rgba(111,143,121,.5); }
.out-撤离 { color: var(--text-soft); }
.out-沦陷 { color: #b25c66; border-color: rgba(125,43,53,.6); }
.out-进行中 { color: var(--risk-c); border-color: rgba(182,162,94,.5); }
.history-info { flex: 1; display: flex; flex-direction: column; gap: 3px; }
.history-info strong { color: var(--text); font-size: 12px; font-weight: 500; }
.history-sub { color: var(--text-dim); font-size: 11px; }
.history-time { color: var(--text-dim); font-size: 11px; }
/* 沦陷记录：淡淡污痕纹理 */
.history-row.stained {
  background:
    radial-gradient(120px 40px at 82% 20%, rgba(125,43,53,.16), transparent 70%),
    radial-gradient(90px 50px at 30% 90%, rgba(90,30,38,.1), transparent 70%);
}

/* 结局选择 */
.finish-hint { color: var(--text-dim); font-size: 12px; margin-bottom: 13px; }
.finish-options { display: flex; gap: 10px; flex-wrap: wrap; }
.finish-opt {
  flex: 1; min-width: 130px; padding: 12px;
  border: 1px solid var(--border); border-radius: 2px;
  background: rgba(255,255,255,.02); color: var(--text);
  font-family: inherit; cursor: pointer; text-align: left;
  transition: border-color .25s ease, background .25s ease;
}
.finish-opt b { display: block; font-size: 13px; margin-bottom: 5px; font-weight: 600; }
.finish-opt span { font-size: 11px; color: var(--text-dim); }
.finish-opt.ok:hover { border-color: rgba(111,143,121,.6); background: rgba(111,143,121,.08); }
.finish-opt.ok b { color: var(--success); }
.finish-opt.mid:hover { border-color: var(--primary); }
.finish-opt.mid b { color: var(--text-soft); }
.finish-opt.bad:hover { border-color: var(--blood); background: rgba(143,53,64,.1); }
.finish-opt.bad b { color: var(--blood-soft); }
</style>
