<template>
  <div class="mission-board-page">
    <!-- 全屏铺底背景图 + 遮罩 / 雾气 -->
    <img class="mb-bg" :src="missionBg" alt="" aria-hidden="true">
    <div class="mb-shade" aria-hidden="true"></div>
    <div class="mb-fog" aria-hidden="true"></div>

    <!-- 全局质感：顶部进度条 / 噪点颗粒 / 暗角 / 飘灰 -->
    <div class="ex-progress" :style="{ transform: 'scaleX(' + progress + ')' }"></div>
    <div class="ex-grain" aria-hidden="true"></div>
    <div class="ex-vignette" aria-hidden="true"></div>
    <div class="ex-ash" aria-hidden="true">
      <i
        v-for="(p, i) in ash" :key="i"
        :style="{ left: p.left + '%', width: p.size + 'px', height: p.size + 'px', animationDuration: p.dur + 's', animationDelay: p.delay + 's', '--dx': p.dx + 'px' }"
      ></i>
    </div>

    <!-- 应用导航（保持站内一致） -->
    <div class="ex-container ex-topnav">
      <SectNav active="mission" :username="username" @nav="k => emit('nav', k)" @logout="emit('logout')" />
    </div>

    <main class="ex-container ex-main">
      <!-- ================= HERO ================= -->
      <section class="ex-hero" id="top">
        <div class="hero-eyebrow-row">
          <div class="eyebrow">MYSTERY REVIVAL · COMMISSION BOARD</div>
          <div class="hero-wallet">
            <span>进行中 <b>{{ ongoingIds.length }}</b></span>
            <span>存档 <b>{{ history.length }}</b></span>
          </div>
        </div>
        <h1 class="mb-title">委<span class="g">托</span></h1>
        <div class="hero-en">CONTRACTS · INVESTIGATE &amp; CONTAIN</div>
        <p class="hero-lead">调查与收容委托皆以火漆封缄于此。核对危险等级、侵蚀预估与风险备注，确认自己承受得起代价，再落印接取——每一纸文书背后，都是尚未平息的诡异。</p>
        <div class="laws">
          <div class="law" v-for="(l, i) in laws" :key="i">
            <b>IRON LAW · 0{{ i + 1 }}</b>
            <span>{{ l }}</span>
          </div>
        </div>

        <!-- 数字统计 -->
        <div class="stats">
          <div class="stat"><b>{{ totalCommissions }}</b><span>在册委托</span></div>
          <div class="stat"><b>{{ ongoingIds.length }}</b><span>进行中</span></div>
          <div class="stat"><b>{{ list.length }}</b><span>当前筛选</span></div>
          <div class="stat"><b>{{ history.length }}</b><span>历史存档</span></div>
        </div>

        <!-- 危险等级筛选：档案标签 -->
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
          <button type="button" class="risk-tag all-tag" :class="{ on: activeRisk === '' }" @click="switchRisk('')">全部</button>
        </div>
      </section>

      <!-- ================= 壹 · 委托清单 ================= -->
      <section class="ex-sec s-list">
        <div class="giant-num" aria-hidden="true">壹<em class="gn-seal">印</em></div>
        <header class="sec-head">
          <div class="sec-kicker"><span class="cn">壹</span><span>SECTION 01 · OPEN CONTRACTS</span></div>
          <h2 class="sec-title">委托清单</h2>
          <div class="sec-en">SEALED CONTRACTS · REVIEW BEFORE ACCEPTING</div>
          <p class="sec-desc">按危险等级筛选封存的委托卷宗。接取即立契，进入鬼域前请核对<strong>事发地点、简报与风险备注</strong>，量力而行。</p>
        </header>

        <p v-if="error" class="ex-state-inline">{{ error }}</p>
        <p v-else-if="!loading && !list.length" class="ex-state-inline">此等级暂无委托</p>
        <div v-else class="mission-grid">
          <article v-for="(c, idx) in list" :key="c.id" class="mission-item" :class="'risk-line-' + c.riskLevel">
            <div class="r-top">
              <span class="r-idx">FILE NO.{{ String(idx + 1).padStart(2, '0') }}</span>
              <div class="r-badges">
                <span class="gx-badge gx-risk mb-risk" :class="'gx-risk-' + c.riskLevel">{{ c.riskLevel }}</span>
                <span class="re-seal-mini" aria-hidden="true">印</span>
              </div>
            </div>
            <h3>{{ c.title }}</h3>
            <dl class="mission-desc">
              <dt>事发地点</dt><dd>{{ c.location }}</dd>
              <dt>简　报</dt><dd>{{ c.briefing }}</dd>
              <dt>侵蚀预估</dt><dd :class="'er-' + c.erosionRisk">{{ c.erosionRisk }}</dd>
            </dl>
            <p v-if="c.riskNotes" class="mission-risknote"><span>风险备注</span>{{ c.riskNotes }}</p>
            <div class="mission-reward">报酬 <b>{{ c.rewardCoins }}</b> 诡币</div>
            <div class="mission-actions">
              <button type="button" class="rl-btn" @click="openDossier(c)">查看卷宗</button>
              <button
                v-if="!isOngoing(c.id)"
                type="button" class="rl-btn rl-btn-red"
                :disabled="busyId === c.id" @click="doAccept(c)"
              >{{ busyId === c.id ? '接取中…' : '接取委托' }}</button>
              <template v-else>
                <button
                  v-if="!hasInstance(c.id)"
                  type="button" class="rl-btn rl-btn-red"
                  :disabled="busyId === c.id" @click="doEnter(c)"
                >{{ busyId === c.id ? '进入中…' : '进入鬼域' }}</button>
                <button
                  v-else type="button" class="rl-btn rl-btn-red"
                  :disabled="busyId === c.id" @click="resumeDomain(c)"
                >继续调查</button>
                <button type="button" class="rl-btn" @click="openFinish(c)">放弃委托</button>
              </template>
            </div>
          </article>
        </div>
      </section>

      <!-- ================= 贰 · 任务存档 ================= -->
      <section class="ex-sec s-history">
        <div class="giant-num" aria-hidden="true">贰<em class="gn-seal">档</em></div>
        <header class="sec-head">
          <div class="sec-kicker"><span class="cn">贰</span><span>SECTION 02 · FIELD ARCHIVE</span></div>
          <h2 class="sec-title">历史存档</h2>
          <div class="sec-en">CASE RECORDS · SETTLED &amp; FILED</div>
          <p class="sec-desc">已结案的委托记录在此归档。收容成功、撤离或沦陷，都将如实计入<strong>侵蚀档位与诡币结算</strong>。</p>
        </header>

        <div class="history-wrap">
          <div class="history-head"><span>结案记录</span><b>{{ history.length }}</b></div>
          <p v-if="!history.length" class="ex-state-inline">暂无任务记录</p>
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
      </section>

      <!-- 卷宗详情弹层 -->
      <div v-if="dossier" class="rl-overlay" @click.self="dossier = null">
        <div class="rl-modal classified">
          <button class="rl-modal-close" @click="dossier = null" aria-label="关闭">×</button>
          <div class="classified-mark">机密 · 仅限调查员本人</div>
          <div class="fm-top">COMMISSION · CONFIDENTIAL DOSSIER</div>
          <h3 class="rl-modal-title">{{ dossier.title }}</h3>
          <dl class="rl-desc">
            <dt>事发地点</dt><dd>{{ dossier.location }}</dd>
            <dt>危险等级</dt><dd><span class="gx-badge gx-risk mb-risk" :class="'gx-risk-' + dossier.riskLevel">{{ dossier.riskLevel }}</span></dd>
            <dt>侵蚀风险</dt><dd>{{ dossier.erosionRisk }}</dd>
            <dt>风险备注</dt><dd>{{ dossier.riskNotes || '无' }}</dd>
            <dt>简　报</dt><dd>{{ dossier.briefing }}</dd>
          </dl>
          <div class="rl-content">{{ dossier.dossier || '（卷宗尚未解密）' }}</div>
          <div class="rl-modal-actions"><button type="button" class="rl-btn" @click="dossier = null">关闭档案</button></div>
        </div>
      </div>

      <!-- 结束委托弹层 -->
      <div v-if="finishTarget" class="rl-overlay" @click.self="finishTarget = null">
        <div class="rl-modal">
          <button class="rl-modal-close" @click="finishTarget = null" aria-label="关闭">×</button>
          <div class="fm-top">RECORD THE OUTCOME · 结案笔录</div>
          <h3 class="rl-modal-title finish-title">记录委托结局</h3>
          <p class="finish-target">{{ finishTarget.title }}</p>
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
          <div class="rl-modal-actions"><button type="button" class="rl-btn" @click="finishTarget = null">取消</button></div>
        </div>
      </div>
    </main>
  </div>
</template>

<script setup>
import { computed, inject, onMounted, onUnmounted, ref } from 'vue'
import SectNav from './SectNav.vue'
import { useToast } from '../composables/useToast'
import {
  gxCommissions, gxRiskCounts, gxCommissionDetail,
  gxAcceptCommission, gxFinishCommission, gxCommissionHistory,
  gxDomainEnter, gxDomainHistory
} from '../api/gx'
import missionBg from '../assets/mission-bg.jpg'

const props = defineProps({ username: { type: String, required: true } })
const emit = defineEmits(['nav', 'logout'])
const { showToast } = useToast()
const enterDomain = inject('enterDomain', () => {})

const laws = [
  '委托以火漆封缄，接取即立契，中途不可反悔。',
  '危险等级越高，事发地侵蚀越烈——核对风险备注后再落印。',
  '卷宗只向接取者解密，泄露调查细节者，后果自负。'
]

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
const progress = ref(0)
// 进行中的副本实例：commissionId -> instanceId
const activeInstances = ref({})

const totalCommissions = computed(() =>
  Object.values(riskCounts.value || {}).reduce((s, n) => s + (Number(n) || 0), 0)
)

/* 飘灰粒子（暖金 / 火漆微粒） */
const ash = Array.from({ length: 16 }, (_, i) => ({
  left: (i * 37 + 8) % 100,
  size: 2 + ((i * 5) % 3),
  dur: 12 + ((i * 7) % 12),
  delay: -((i * 3) % 18),
  dx: ((i % 5) - 2) * 26
}))

function isOngoing(id) { return ongoingIds.value.includes(id) }
function hasInstance(id) { return !!activeInstances.value[id] }
function fmtTime(t) { return t ? String(t).replace('T', ' ').slice(0, 16) : '' }

function onScroll() {
  const doc = document.documentElement
  const max = doc.scrollHeight - doc.clientHeight
  progress.value = max > 0 ? Math.min(1, Math.max(0, window.scrollY / max)) : 0
}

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
    const items = await gxDomainHistory(props.username)
    const map = {}
    ;(items || []).filter(i => i.status === '进行中').forEach(i => { map[i.commissionId] = i.id })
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

onMounted(() => {
  window.addEventListener('scroll', onScroll, { passive: true })
  onScroll()
  loadRiskCounts(); loadList(); loadHistory(); loadInstances()
})
onUnmounted(() => window.removeEventListener('scroll', onScroll))
</script>

<style scoped>
/* ============================================================
   委托页风格：与探索/诡物同源而异调 —— 全屏铺底火漆卷宗 /
   宣纸衬线字 / 朱砂火漆 / 符纸暗金 / 左对齐文字直浮背景
   ============================================================ */
.mission-board-page {
  --ex-bg: #060504;
  --ex-paper: #ebe3d3;
  --ex-dim: #a9a292;
  --ex-muted: #7d7567;
  --ex-red: #8e1d1a;          /* 火漆朱砂暗红 */
  --ex-red-b: #d63b32;        /* 火漆亮红 */
  --ex-gold: #c8a96a;         /* 符纸暗金 */
  --ex-line: rgba(235, 227, 211, .14);
  --ex-green: #8fb89b;
  --ex-serif: "Noto Serif SC", "Source Han Serif SC", "Songti SC", "STSong", "SimSun", Georgia, serif;
  --ex-display: "ZCOOL XiaoWei", "Noto Serif SC", "Songti SC", "STSong", "SimSun", serif;
  --ex-brush: "Ma Shan Zheng", "STKaiti", "KaiTi", "Kaiti SC", "Songti SC", serif;
  --ex-latin: "Cinzel", "Times New Roman", Georgia, serif;

  width: 100vw;
  margin-left: calc(50% - 50vw);
  padding-bottom: 0;
  background: var(--ex-bg);
  color: var(--ex-paper);
  font-family: var(--ex-serif);
  line-height: 1.7;
  position: relative;
  overflow-x: clip;
  text-align: left;
  isolation: isolate;
}
.mission-board-page ::selection { background: var(--ex-red); color: #fff; }
:global(html:has(.mission-board-page)), :global(body:has(.mission-board-page)) { overflow-x: hidden; }
.ex-container { width: min(1240px, calc(100% - 48px)); margin: 0 auto; position: relative; z-index: 2; }
.ex-topnav { padding-top: 14px; position: relative; z-index: 20; }
.ex-topnav :deep(.navbar) { border-bottom-color: var(--ex-line); }
.ex-topnav :deep(.nav-title) { color: var(--ex-paper); }
.ex-topnav :deep(.nav-links li.active) { color: var(--ex-paper); }
.ex-topnav :deep(.nav-links li.active::after) { background: var(--ex-red-b); }
.ex-main { padding-bottom: 40px; }

/* ---------- 全屏铺底背景图（固定铺满整个视口） ---------- */
.mb-bg {
  position: fixed; inset: 0; width: 100vw; height: 100vh; object-fit: cover;
  object-position: center center; z-index: -3; pointer-events: none;
  filter: brightness(1.06) contrast(1.03) saturate(.9); transform: scale(1.04);
  animation: mbZoom 40s ease-in-out infinite alternate;
}
@keyframes mbZoom { to { transform: scale(1.12) translateY(-1.2%); } }
.mb-shade {
  position: fixed; inset: 0; z-index: -2; pointer-events: none;
  background:
    linear-gradient(90deg, rgba(6, 5, 4, .82) 0%, rgba(6, 5, 4, .52) 34%, rgba(6, 5, 4, .16) 68%, rgba(6, 5, 4, .4) 100%),
    linear-gradient(180deg, rgba(6, 5, 4, .66) 0%, rgba(6, 5, 4, .16) 26%, rgba(6, 5, 4, .3) 64%, rgba(6, 5, 4, .86) 100%);
}
.mb-fog {
  position: fixed; inset: 0; z-index: -1; pointer-events: none; filter: blur(14px);
  background:
    radial-gradient(58% 36% at 18% 74%, rgba(200, 169, 106, .1), transparent 70%),
    radial-gradient(50% 34% at 84% 82%, rgba(142, 29, 26, .12), transparent 70%);
  animation: mbFog 20s ease-in-out infinite alternate;
}
@keyframes mbFog { to { transform: translateX(4%) translateY(-2%) scale(1.06); } }

/* ---------- 全局质感 ---------- */
.ex-progress {
  position: fixed; top: 0; left: 0; right: 0; height: 2px; z-index: 46;
  background: linear-gradient(90deg, var(--ex-red), var(--ex-gold));
  transform-origin: left; transform: scaleX(0);
}
.ex-grain {
  position: fixed; inset: -12%; z-index: 43; pointer-events: none; opacity: .07; mix-blend-mode: overlay;
  background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='260' height='260'%3E%3Cfilter id='n'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='.82' numOctaves='2' stitchTiles='stitch'/%3E%3C/filter%3E%3Crect width='260' height='260' filter='url(%23n)' opacity='.7'/%3E%3C/svg%3E");
  animation: grainShift 1.1s steps(3) infinite;
}
@keyframes grainShift {
  0% { transform: translate(0, 0); }
  33% { transform: translate(-1.2%, .8%); }
  66% { transform: translate(.9%, -1%); }
  100% { transform: translate(0, 0); }
}
.ex-vignette {
  position: fixed; inset: 0; z-index: 42; pointer-events: none;
  background: radial-gradient(ellipse at 50% 45%, transparent 50%, rgba(0, 0, 0, .56) 100%);
}
.ex-ash { position: fixed; inset: 0; z-index: 44; pointer-events: none; overflow: hidden; }
.ex-ash i {
  position: absolute; bottom: -12px; border-radius: 50%;
  background: rgba(214, 184, 122, .55); filter: blur(.6px); box-shadow: 0 0 6px rgba(200, 169, 106, .45);
  animation-name: ashUp; animation-timing-function: linear; animation-iteration-count: infinite; opacity: 0;
}
@keyframes ashUp {
  0% { transform: translate(0, 0); opacity: 0; }
  10% { opacity: .7; }
  85% { opacity: .3; }
  100% { transform: translate(var(--dx, 20px), -105vh); opacity: 0; }
}

/* ============================================================
   HERO
   ============================================================ */
.ex-hero { position: relative; padding: 54px 0 24px; }
.hero-eyebrow-row { display: flex; align-items: center; justify-content: space-between; gap: 16px; flex-wrap: wrap; }
.eyebrow { display: flex; align-items: center; gap: 14px; font-family: var(--ex-latin); font-size: 11.5px; letter-spacing: .4em; color: #cdc3ad; }
.eyebrow::before { content: ""; width: 44px; height: 1px; background: var(--ex-red-b); flex-shrink: 0; }
.hero-wallet { display: flex; align-items: center; gap: 18px; font-size: 12px; letter-spacing: .16em; color: var(--ex-muted); }
.hero-wallet b { color: var(--ex-paper); font-weight: 600; margin-left: 6px; font-size: 13px; }
.ex-hero h1.mb-title {
  font-size: clamp(46px, 7.2vw, 96px); font-weight: 900; line-height: 1.02; letter-spacing: .04em;
  margin: 22px 0 6px; color: #f2ece0; text-shadow: 0 6px 60px rgba(0, 0, 0, .9);
}
.ex-hero h1.mb-title .g { color: var(--ex-red-b); text-shadow: 0 0 60px rgba(214, 59, 50, .45); }
.hero-en { font-family: var(--ex-latin); letter-spacing: .54em; font-size: clamp(11px, 1.3vw, 15px); color: #d6bc8a; margin: 4px 0 26px; }
.hero-lead { max-width: 600px; font-size: 16px; line-height: 2.05; color: #d3c9b6; }
.laws { display: grid; grid-template-columns: repeat(3, 1fr); gap: 0; border-top: 1px solid var(--ex-line); border-bottom: 1px solid var(--ex-line); margin: 34px 0 0; }
.law { padding: 22px 26px 22px 0; border-right: 1px solid var(--ex-line); }
.law:not(:first-child) { padding-left: 26px; }
.law:last-child { border-right: 0; }
.law b { display: block; font-family: var(--ex-latin); font-size: 9.5px; letter-spacing: .3em; color: var(--ex-gold); font-weight: 600; margin-bottom: 10px; }
.law span { font-size: 14px; letter-spacing: .04em; font-weight: 600; color: var(--ex-paper); }

/* 数字统计 */
.stats { display: grid; grid-template-columns: repeat(4, 1fr); border-top: 1px solid var(--ex-line); border-bottom: 1px solid var(--ex-line); margin: 36px 0 0; }
.stat { padding: 22px 24px; border-right: 1px solid var(--ex-line); }
.stat:first-child { padding-left: 0; }
.stat:last-child { border-right: 0; }
.stat b { display: block; font-family: var(--ex-display); font-size: 42px; line-height: 1.1; color: #f2ece0; letter-spacing: .04em; font-weight: 400; }
.stat span { display: block; font-size: 12.5px; letter-spacing: .22em; color: var(--ex-muted); margin-top: 6px; }

/* 危险等级筛选：档案标签 */
.risk-filter { display: flex; align-items: center; gap: 9px; flex-wrap: wrap; margin: 28px 0 0; }
.filter-label { font-size: 12px; letter-spacing: .24em; color: var(--ex-dim); margin-right: 8px; }
.risk-tag {
  padding: 6px 15px;
  border: 1px solid var(--ex-line);
  background: rgba(255, 255, 255, .02);
  font-family: var(--ex-serif);
  font-size: 13px;
  letter-spacing: .12em;
  color: var(--ex-dim);
  cursor: pointer;
  transition: color .25s ease, border-color .25s ease, background .25s ease;
}
.risk-tag small { font-family: var(--ex-latin); font-size: 10px; opacity: .7; margin-left: 4px; }
.risk-tag.on { background: rgba(235, 227, 211, .08); color: var(--ex-paper); border-color: rgba(235, 227, 211, .5); }
.risk-tag.lv-D.on { color: var(--ex-green); border-color: rgba(143, 184, 155, .6); }
.risk-tag.lv-C.on { color: var(--ex-gold); border-color: rgba(200, 169, 106, .6); }
.risk-tag.lv-B.on { color: #d99a62; border-color: rgba(217, 154, 98, .6); }
.risk-tag.lv-A.on { color: #e07a70; border-color: rgba(214, 59, 50, .65); }
.risk-tag.lv-S.on { color: #ff6b62; border-color: rgba(214, 59, 50, .9); background: rgba(142, 29, 26, .22); }

/* ============================================================
   分区通用（全屏背景直透，文字左对齐浮于背景上）
   ============================================================ */
.ex-sec { position: relative; padding: 118px 0 110px; }
.s-list { --acc: #c8a96a; }
.s-history { --acc: #d63b32; }
/* 巨型水印：与探索页可探索鬼域/鬼当铺一致的横排淡数字，旁缀小印章 */
.giant-num {
  position: absolute; right: -14px; top: -52px; z-index: -1; pointer-events: none; user-select: none;
  display: flex; align-items: flex-start; gap: 10px;
  font-family: var(--ex-display); font-size: clamp(150px, 21vw, 300px); font-weight: 900; line-height: 1;
  color: rgba(235, 227, 211, .045); letter-spacing: 0;
}
.giant-num .gn-seal {
  display: inline-flex; align-items: center; justify-content: center; font-style: normal;
  font-family: var(--ex-brush); font-size: clamp(18px, 2vw, 28px); line-height: 1;
  width: clamp(34px, 3.6vw, 48px); height: clamp(34px, 3.6vw, 48px); margin-top: 26px;
  color: rgba(214, 59, 50, .55); border: 2px solid rgba(214, 59, 50, .42);
  transform: rotate(-7deg);
}
.s-history .giant-num { color: rgba(214, 59, 50, .06); }
.s-history .giant-num .gn-seal { color: rgba(200, 169, 106, .5); border-color: rgba(200, 169, 106, .4); }

.sec-head { position: relative; margin-bottom: 44px; max-width: 880px; }
.sec-kicker {
  display: flex; align-items: center; gap: 14px; font-family: var(--ex-latin); font-size: 11.5px;
  letter-spacing: .4em; color: var(--acc); margin-bottom: 14px; flex-wrap: wrap;
}
.sec-kicker .cn { font-family: var(--ex-serif); letter-spacing: .2em; font-weight: 700; }
.sec-kicker::before { content: ""; width: 34px; height: 1px; background: currentColor; flex-shrink: 0; }
.sec-title { font-size: clamp(38px, 5.4vw, 74px); font-weight: 900; letter-spacing: .08em; line-height: 1.12; margin-bottom: 8px; color: var(--ex-paper); }
.s-list .sec-title { text-shadow: 0 0 54px rgba(200, 169, 106, .28); }
.s-history .sec-title { text-shadow: 0 0 60px rgba(214, 59, 50, .35); }
.sec-en { font-family: var(--ex-latin); letter-spacing: .42em; font-size: 11.5px; color: var(--ex-muted); margin-bottom: 20px; }
.sec-desc { font-size: 16px; line-height: 2.05; color: #c7bda9; max-width: 740px; }
.sec-desc strong { color: #f0e6d2; font-weight: 700; }
.ex-state-inline { font-size: 14px; letter-spacing: .16em; color: var(--ex-muted); padding: 34px 0; border: 1px dashed var(--ex-line); text-align: center; }

/* 委托卡片网格：卷宗火漆质感 */
.mission-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 22px; }
.mission-item {
  position: relative; display: flex; flex-direction: column; overflow: hidden;
  border: 1px solid rgba(200, 169, 106, .18); background: linear-gradient(180deg, rgba(18, 15, 12, .95), rgba(8, 7, 6, .97));
  padding: 24px 24px 20px; transition: transform .45s cubic-bezier(.2, .8, .2, 1), border-color .45s, box-shadow .45s;
}
/* 顶部风险等级线 */
.mission-item::before {
  content: ""; position: absolute; top: 0; left: 0; right: 0; height: 2px; opacity: .9;
  background: linear-gradient(90deg, transparent, rgba(143, 184, 155, .55), transparent);
}
.mission-item.risk-line-C::before { background: linear-gradient(90deg, transparent, rgba(200, 169, 106, .65), transparent); }
.mission-item.risk-line-B::before { background: linear-gradient(90deg, transparent, rgba(217, 154, 98, .75), transparent); }
.mission-item.risk-line-A::before { background: linear-gradient(90deg, transparent, rgba(214, 59, 50, .85), transparent); }
.mission-item.risk-line-S::before { background: linear-gradient(90deg, transparent, #e0483e, transparent); box-shadow: 0 1px 10px rgba(224, 72, 62, .55); }
.mission-item:hover { transform: translateY(-6px); border-color: rgba(200, 169, 106, .55); box-shadow: 0 28px 60px -24px rgba(0, 0, 0, .95), 0 0 30px -16px rgba(200, 169, 106, .35); }
.r-top { display: flex; justify-content: space-between; align-items: center; gap: 10px; }
.r-idx { font-family: var(--ex-latin); font-size: 10.5px; letter-spacing: .3em; color: var(--ex-gold); opacity: .9; }
.r-badges { display: flex; align-items: center; gap: 8px; }
/* 火漆「印」字小印 */
.re-seal-mini {
  display: inline-flex; align-items: center; justify-content: center;
  width: 20px; height: 20px; font-family: var(--ex-brush); font-size: 13px; line-height: 1;
  color: #f3e7e4; background: rgba(142, 29, 26, .85); border: 1px solid rgba(214, 59, 50, .7);
  transform: rotate(-8deg); flex-shrink: 0;
}
.mission-item h3 { font-size: clamp(18px, 1.5vw, 22px); font-weight: 800; letter-spacing: .04em; margin: 18px 0 10px; color: #f2ece0; }
.mission-desc { display: grid; grid-template-columns: 62px 1fr; gap: 7px 10px; font-size: 12.5px; margin: 0; line-height: 1.65; }
.mission-desc dt { color: var(--ex-muted); letter-spacing: .08em; }
.mission-desc dd { color: #c7bda9; }
.mission-desc dd.er-低 { color: #c7bda9; }
.mission-desc dd.er-中 { color: var(--ex-gold); }
.mission-desc dd.er-高 { color: #e0a366; }
.mission-desc dd.er-极高 { color: #ff8a80; }
/* 风险备注：朱砂符纸封条质感 */
.mission-risknote {
  position: relative; margin-top: 12px; padding: 9px 11px;
  border: 1px dashed rgba(214, 59, 50, .38); border-left: 2px solid rgba(214, 59, 50, .85);
  background: linear-gradient(90deg, rgba(142, 29, 26, .14), rgba(200, 169, 106, .04));
  color: #bdb4a2; font-size: 11.5px; line-height: 1.75;
}
.mission-risknote span { display: block; margin-bottom: 3px; color: #e06a60; font-size: 10.5px; letter-spacing: .24em; }
.mission-reward { margin-top: 12px; padding-top: 11px; border-top: 1px solid var(--ex-line); font-size: 12.5px; letter-spacing: .1em; color: var(--ex-dim); }
.mission-reward b { color: var(--ex-gold); font-family: var(--ex-display); font-weight: 700; font-size: 16px; margin: 0 3px; }
.mission-actions { display: flex; gap: 8px; margin-top: 16px; flex-wrap: wrap; }
.rl-btn {
  display: inline-flex; align-items: center; justify-content: center; padding: 8px 14px;
  font-family: var(--ex-serif); font-weight: 700; letter-spacing: .16em; font-size: 12px;
  border: 1px solid rgba(200, 169, 106, .32); cursor: pointer; background: transparent; color: var(--ex-paper); transition: .3s;
}
.rl-btn:hover:not(:disabled) { border-color: var(--ex-gold); background: rgba(200, 169, 106, .1); }
.rl-btn:disabled { opacity: .5; cursor: wait; }
.rl-btn-red { border-color: rgba(214, 59, 50, .55); color: #ff9a8f; }
.rl-btn-red:hover:not(:disabled) { border-color: var(--ex-red-b); background: rgba(142, 29, 26, .26); color: #fff; }

/* 历史存档 */
.history-wrap { border: 1px solid var(--ex-line); background: rgba(12, 10, 8, .72); }
.history-head { display: flex; justify-content: space-between; align-items: center; padding: 14px 18px; border-bottom: 1px solid var(--ex-line); font-size: 12px; letter-spacing: .22em; color: var(--ex-dim); }
.history-head b { font-family: var(--ex-latin); color: var(--ex-gold); font-size: 14px; }
.history-wrap .ex-state-inline { border: 0; }
.history-list { list-style: none; margin: 0; padding: 0; display: flex; flex-direction: column; }
.history-row { display: flex; align-items: center; gap: 14px; padding: 13px 18px; border-bottom: 1px solid var(--ex-line); }
.history-row:last-child { border-bottom: none; }
.history-outcome { min-width: 60px; text-align: center; padding: 3px 8px; border: 1px solid var(--ex-line); font-size: 11px; letter-spacing: .1em; flex-shrink: 0; }
.out-收容成功 { color: var(--ex-green); border-color: rgba(143, 184, 155, .55); }
.out-撤离 { color: var(--ex-dim); }
.out-沦陷 { color: #e07a70; border-color: rgba(214, 59, 50, .6); }
.out-进行中 { color: var(--ex-gold); border-color: rgba(200, 169, 106, .5); }
.history-info { flex: 1; display: flex; flex-direction: column; gap: 3px; }
.history-info strong { color: var(--ex-paper); font-size: 13px; font-weight: 600; letter-spacing: .04em; }
.history-sub { color: var(--ex-muted); font-size: 11.5px; }
.history-time { color: var(--ex-muted); font-size: 11px; font-family: var(--ex-latin); }
.history-row.stained {
  background:
    radial-gradient(120px 40px at 82% 20%, rgba(142, 29, 26, .18), transparent 70%),
    radial-gradient(90px 50px at 30% 90%, rgba(90, 30, 38, .12), transparent 70%);
}

/* 机密文档 / 结案弹层 */
.rl-overlay { position: fixed; inset: 0; z-index: 60; display: flex; align-items: center; justify-content: center; padding: 24px; background: rgba(0, 0, 0, .84); backdrop-filter: blur(4px); }
.rl-modal {
  position: relative; width: min(620px, 100%); max-height: 86vh; overflow-y: auto;
  background: #0e0c0a; border: 1px solid rgba(200, 169, 106, .26); border-left: 3px solid var(--ex-red-b);
  padding: 34px 36px 30px; color: var(--ex-paper); box-shadow: 0 40px 100px rgba(0, 0, 0, .95);
}
.rl-modal-close { position: absolute; top: 12px; right: 16px; border: 0; background: none; color: var(--ex-muted); font-size: 28px; line-height: 1; cursor: pointer; }
.rl-modal-close:hover { color: var(--ex-paper); }
.classified-mark { display: inline-block; float: right; font-size: 10px; letter-spacing: .2em; color: #ff9a8f; border: 1px solid rgba(214, 59, 50, .55); padding: 2px 8px; }
.fm-top { font-family: var(--ex-latin); font-size: 11px; letter-spacing: .42em; color: var(--ex-gold); margin: 4px 0 12px; }
.rl-modal-title { font-family: var(--ex-display); font-size: clamp(28px, 4vw, 42px); font-weight: 700; letter-spacing: .06em; color: #f2ece0; margin-bottom: 24px; }
.finish-target { color: var(--ex-gold); font-size: 14px; letter-spacing: .1em; margin: -12px 0 10px; }
.finish-hint { color: var(--ex-dim); font-size: 12.5px; margin-bottom: 16px; letter-spacing: .06em; }
.rl-desc { display: grid; grid-template-columns: 96px 1fr; gap: 10px 14px; border-top: 1px solid var(--ex-line); border-bottom: 1px solid var(--ex-line); padding: 18px 0; font-size: 13px; }
.rl-desc dt { color: var(--ex-muted); letter-spacing: .16em; }
.rl-desc dd { color: #e5dccb; letter-spacing: .04em; }
.rl-content { margin: 20px 0 26px; padding: 16px 18px; border: 1px dashed rgba(214, 59, 50, .32); border-left: 2px solid rgba(214, 59, 50, .8); background: linear-gradient(90deg, rgba(142, 29, 26, .12), rgba(200, 169, 106, .04)); color: #cdc3b0; font-size: 14px; line-height: 2; letter-spacing: .04em; white-space: pre-wrap; }
.rl-modal-actions { display: flex; justify-content: flex-end; }
.finish-options { display: flex; gap: 10px; flex-wrap: wrap; }
.finish-opt {
  flex: 1; min-width: 130px; padding: 13px;
  border: 1px solid var(--ex-line); background: rgba(255, 255, 255, .02); color: var(--ex-paper);
  font-family: inherit; cursor: pointer; text-align: left; transition: border-color .25s ease, background .25s ease;
}
.finish-opt b { display: block; font-size: 13px; margin-bottom: 5px; font-weight: 700; letter-spacing: .1em; }
.finish-opt span { font-size: 11px; color: var(--ex-muted); }
.finish-opt.ok:hover { border-color: rgba(143, 184, 155, .65); background: rgba(143, 184, 155, .09); }
.finish-opt.ok b { color: var(--ex-green); }
.finish-opt.mid:hover { border-color: var(--ex-gold); background: rgba(200, 169, 106, .09); }
.finish-opt.mid b { color: var(--ex-paper); }
.finish-opt.bad:hover { border-color: var(--ex-red-b); background: rgba(142, 29, 26, .16); }
.finish-opt.bad b { color: #ff8a80; }

@media (max-width: 1080px) {
  .laws { grid-template-columns: 1fr; }
  .law { border-right: 0; border-bottom: 1px solid var(--ex-line); padding: 14px 0; }
  .law:not(:first-child) { padding-left: 0; }
  .law:last-child { border-bottom: 0; }
  .mission-grid { grid-template-columns: repeat(2, 1fr); }
}
@media (max-width: 700px) {
  .stats { grid-template-columns: repeat(2, 1fr); }
  .stat:nth-child(2) { border-right: 0; }
  .stat:nth-child(-n+2) { border-bottom: 1px solid var(--ex-line); }
  .stat:nth-child(3) { padding-left: 0; }
  .mission-grid { grid-template-columns: 1fr; }
  .giant-num { top: -18px; right: -8px; gap: 6px; font-size: 132px; }
  .giant-num .gn-seal { width: 30px; height: 30px; margin-top: 14px; }
}
</style>
