<template>
  <div class="tame-board-page">
    <!-- 全屏铺底背景图 + 遮罩 / 雾气 -->
    <img class="mb-bg" :src="tameBg" alt="" aria-hidden="true">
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
      <SectNav active="tame" :username="username" @nav="k => emit('nav', k)" @logout="emit('logout')" />
    </div>

    <main class="ex-container ex-main">
      <!-- ================= HERO ================= -->
      <section class="ex-hero" id="top">
        <div class="hero-eyebrow-row">
          <div class="eyebrow">MYSTERY REVIVAL · TAMING RITUAL</div>
          <div class="hero-wallet">
            <span>驾驭中 <b>{{ data.active?.length || 0 }}</b></span>
            <span>封存 <b>{{ data.sealed?.length || 0 }}</b></span>
          </div>
        </div>
        <h1 class="tb-title">驭<span class="g">诡</span></h1>
        <div class="hero-en">TAMING THE ANOMALY · PRICE OF POWER</div>
        <p class="hero-lead">驾驭诡异可获得力量，但它会记住你 —— 每动用一次，侵蚀就更快一分。以相对属性互相制衡，封存多余的诡异，方能在力量与理智之间守住一线。</p>
        <div class="laws">
          <div class="law"><b>IRON LAW · 01</b><span>同持相对属性可点亮拼图，压制侵蚀增速</span></div>
          <div class="law"><b>IRON LAW · 02</b><span>动用力量会立即侵蚀，并推高一档增速</span></div>
          <div class="law"><b>IRON LAW · 03</b><span>封存后不再参与制衡，亦不再加速侵蚀</span></div>
        </div>

        <!-- 数字统计 -->
        <div class="stats">
          <div class="stat"><b>{{ data.active?.length || 0 }}</b><span>驾驭中</span></div>
          <div class="stat"><b>{{ data.sealed?.length || 0 }}</b><span>已封存</span></div>
          <div class="stat"><b>{{ puzzle.done || 0 }}/{{ puzzle.total || 3 }}</b><span>拼图进度</span></div>
          <div class="stat"><b :class="{ 'stat-warn': (balance.growthPerTurn || 0) > 0 }">+{{ balance.growthPerTurn || 0 }}%</b><span>每回合增速</span></div>
        </div>

        <!-- 侵蚀增速警告：朱砂符纸封条 -->
        <div v-if="(balance.growthPerTurn || 0) > 0" class="growth-warn">
          <span class="gw-mark">警</span>
          <div class="gw-body">
            <b>当前每回合侵蚀增速 +{{ balance.growthPerTurn || 0 }}%</b>
            <span>频繁动用诡异力量会推高各项侵蚀档位，进而加快增速。请权衡制衡与封存。</span>
          </div>
        </div>
      </section>

      <!-- ================= 壹 · 灵异拼图 ================= -->
      <section class="ex-sec s-puzzle">
        <header class="sec-head">
          <div class="sec-kicker"><span class="cn">壹</span><span>SECTION 01 · OPPOSITE BALANCE</span></div>
          <h2 class="sec-title">灵异拼图</h2>
          <div class="sec-en">COUNTERPOISE · HOLD THE LINE</div>
          <p class="sec-desc">同时驾驭相对属性以互相制衡，抵消侵蚀增速。凑齐每一对，点亮一格拼图——<strong>平衡即是你最后的护身符</strong>。</p>
        </header>

        <div class="puzzle-board">
          <div class="puzzle-progress">
            <span class="puzzle-count">{{ puzzle.done || 0 }} <i>/</i> {{ puzzle.total || 3 }}</span>
            <div class="puzzle-track">
              <div v-for="(p, i) in puzzle.pairs || []" :key="i"
                   class="puzzle-slot" :class="{ lit: p.lit }">
                <span>{{ p.a }}</span><i>↔</i><span>{{ p.b }}</span>
              </div>
            </div>
            <span v-if="puzzle.complete" class="puzzle-perfect">拼图完整 · 侵蚀增速被大幅压制</span>
          </div>
          <p v-if="puzzle.complete" class="balance-good">◎ 制衡闭环已成：相对诡异互相牵制，平衡稳定。</p>
          <p v-else class="balance-tip">凑齐 火↔影 / 时↔梦 / 血↔雾 中的每一对，可点亮一格拼图、降低侵蚀增速。</p>
          <p v-if="balance.manuscriptCut > 0" class="balance-good">◎ 王小明手稿常驻生效：每回合侵蚀增速额外 -{{ balance.manuscriptCut }} 点。</p>
        </div>
      </section>

      <!-- ================= 贰 · 驾驭中 ================= -->
      <section class="ex-sec s-active">
        <header class="sec-head">
          <div class="sec-kicker"><span class="cn">贰</span><span>SECTION 02 · BOUND ANOMALIES</span></div>
          <h2 class="sec-title">驾驭中</h2>
          <div class="sec-en">ACTIVE BONDS · MAX {{ data.maxActive || 6 }}</div>
          <p class="sec-desc">已与本源立契的诡异。动用其力量可解燃眉之急，但每一次召唤，都会让它更深地记住你——<strong>核对禁忌与增速，量力而行</strong>。</p>
        </header>

        <p v-if="!data.active?.length" class="ex-state-inline">尚未驾驭任何诡异。进入鬼域破译规则后，可尝试驾驭本源诡异。</p>
        <div v-else class="tame-grid">
          <article v-for="t in data.active" :key="t.id" class="tame-item" :class="'er-' + t.erosionRate">
            <div class="t-top">
              <span class="t-idx"><span class="t-icon">{{ t.icon || '👁' }}</span> BOND</span>
              <div class="t-badges">
                <span class="gx-badge gx-risk mb-risk" :class="'gx-risk-' + t.riskLevel">{{ t.riskLevel }}</span>
                <span class="rate-badge" :class="'er-' + t.erosionRate">增速 {{ t.erosionRate }}</span>
                <span class="re-seal-mini" aria-hidden="true">印</span>
              </div>
            </div>
            <h3>{{ t.name }}</h3>
            <div class="t-meta">{{ t.riskLevel }} 级 · {{ t.element || '无属性' }}</div>
            <p class="t-ability">{{ t.ability || '未知能力' }}</p>
            <p class="t-passive">被动 · {{ t.passive || '无记录' }}</p>
            <div class="t-stats">
              <span>熟练度 <b>Lv.{{ t.powerLevel || 1 }}</b></span>
              <span>动用次数 <b>{{ t.useCount || 0 }}</b></span>
            </div>
            <p class="t-taboo"><span>禁忌 · TABOO</span>{{ t.taboo || '代价未知，谨慎动用。' }}</p>
            <div class="t-actions">
              <button type="button" class="rl-btn rl-btn-red" @click="askExert(t)">动用力量</button>
              <button type="button" class="rl-btn" @click="doSeal(t, '封存')">封存</button>
            </div>
          </article>
        </div>
      </section>

      <!-- ================= 叁 · 封存 ================= -->
      <section v-if="data.sealed?.length" class="ex-sec s-sealed">
        <header class="sec-head">
          <div class="sec-kicker"><span class="cn">叁</span><span>SECTION 03 · SEALED</span></div>
          <h2 class="sec-title">封存</h2>
          <div class="sec-en">QUIESCENT · NO FURTHER EROSION</div>
          <p class="sec-desc">封存后不再参与制衡，也不会加速侵蚀。若需重新纳入拼图，可再行解封——<strong>但请三思</strong>。</p>
        </header>

        <div class="tame-grid">
          <article v-for="t in data.sealed" :key="t.id" class="tame-item sealed">
            <div class="t-top">
              <span class="t-idx"><span class="t-icon">{{ t.icon || '👁' }}</span> SEALED</span>
              <div class="t-badges">
                <span class="gx-badge gx-tag-plain">封存</span>
                <span class="re-seal-mini" aria-hidden="true">封</span>
              </div>
            </div>
            <h3>{{ t.name }}</h3>
            <div class="t-meta">{{ t.riskLevel }} 级 · {{ t.element || '无属性' }}</div>
            <div class="t-actions">
              <button type="button" class="rl-btn" @click="doSeal(t, '驾驭中')">重新驾驭</button>
            </div>
          </article>
        </div>
      </section>

      <!-- ================= 肆 · 驭鬼辅助 ================= -->
      <section class="ex-sec s-assist">
        <header class="sec-head">
          <div class="sec-kicker"><span class="cn">肆</span><span>SECTION 04 · TAMING AIDS</span></div>
          <h2 class="sec-title">驭鬼辅助</h2>
          <div class="sec-en">RITUAL PROVISIONS · ODDS &amp; BACKLASH</div>
          <p class="sec-desc">在鬼域「尝试驾驭」时可消耗，用以提升成功率、削减反噬。道具只提高胜算，<strong>无法抹去代价</strong>。</p>
        </header>

        <p v-if="!data.assists?.length" class="ex-state-inline">仓库中暂无驭鬼辅助道具，可前往据点采购。</p>
        <div v-else class="assist-grid">
          <div v-for="a in data.assists" :key="a.id" class="assist-item">
            <span class="assist-icon">{{ a.icon }}</span>
            <div class="assist-info">
              <b>{{ a.name }}</b>
              <span class="assist-effect" v-if="assistEffect(a.name)">{{ assistEffect(a.name) }}</span>
              <span class="assist-qty">持有 ×{{ a.quantity }}</span>
            </div>
            <span class="re-seal-mini" aria-hidden="true">物</span>
          </div>
        </div>
        <p class="assist-hint">提示：驭鬼契机无法通过据点购买，只能在鬼当铺以对等任务换来。驾驭失败的概率始终很高，道具只能提高胜算、无法保证成功（成功率封顶 90%）。</p>
      </section>

      <!-- 动用力量二次确认弹层 -->
      <div v-if="exertTarget" class="rl-overlay" @click.self="exertTarget = null">
        <div class="rl-modal">
          <button class="rl-modal-close" @click="exertTarget = null" aria-label="关闭">×</button>
          <div class="classified-mark">高危 · 慎行</div>
          <div class="fm-top">EXERT THE ANOMALY · 动用笔录</div>
          <h3 class="rl-modal-title">动用诡异力量</h3>
          <p class="finish-target">「{{ exertTarget.name }}」</p>
          <p class="confirm-text">确定动用「{{ exertTarget.name }}」的力量吗？</p>
          <p class="exert-warn">
            <span>警告 · WARNING</span>
            动用会立即增加侵蚀，并使该诡异的侵蚀增速上升一档（{{ exertTarget.erosionRate }} → {{ nextRate(exertTarget.erosionRate) }}）。使用越频繁，侵蚀越快。
          </p>
          <div class="rl-modal-actions">
            <button type="button" class="rl-btn" @click="exertTarget = null">放弃</button>
            <button type="button" class="rl-btn rl-btn-red" :disabled="busy" @click="confirmExert">仍然动用</button>
          </div>
        </div>
      </div>
    </main>
  </div>
</template>

<script setup>
import { computed, onMounted, onUnmounted, ref } from 'vue'
import SectNav from './SectNav.vue'
import { useToast } from '../composables/useToast'
import { gxTamed, gxSealGhost, gxExertGhost } from '../api/gx'
import tameBg from '../assets/tame-bg.jpg'

const props = defineProps({ username: { type: String, required: true } })
const emit = defineEmits(['nav', 'logout'])
const { showToast } = useToast()

const data = ref({ active: [], sealed: [], assists: [], puzzle: { done: 0, total: 3, pairs: [] }, balance: {} })
const puzzle = computed(() => data.value.puzzle || {})
const balance = computed(() => data.value.balance || {})
const exertTarget = ref(null)
const busy = ref(false)
const progress = ref(0)

/* 飘灰粒子（暖金 / 火漆微粒） */
const ash = Array.from({ length: 16 }, (_, i) => ({
  left: (i * 37 + 8) % 100,
  size: 2 + ((i * 5) % 3),
  dur: 12 + ((i * 7) % 12),
  delay: -((i * 3) % 18),
  dx: ((i % 5) - 2) * 26
}))

/** 驭鬼辅助道具真实效用（与后端 GxService.tameGhost / balanceOf 一致） */
function assistEffect(name) {
  const n = name || ''
  if (n.includes('契机')) return '驾驭成功率 +40% · 反噬减免 18（一次性）'
  if (n.includes('鬼墨')) return '驾驭成功率 +25% · 反噬减免 12'
  if (n.includes('稳定器')) return '驾驭成功率 +18% · 反噬减免 8'
  if (n.includes('手稿')) return '常驻增益 · 每回合侵蚀增速 -2（永久）'
  return ''
}

const RATE_LADDER = ['极低', '低', '中', '高', '极高']
function nextRate(r) {
  const i = RATE_LADDER.indexOf(r)
  return RATE_LADDER[Math.min(RATE_LADDER.length - 1, (i < 0 ? 0 : i) + 1)]
}

function onScroll() {
  const doc = document.documentElement
  const max = doc.scrollHeight - doc.clientHeight
  progress.value = max > 0 ? Math.min(1, Math.max(0, window.scrollY / max)) : 0
}

async function load() {
  try { data.value = await gxTamed(props.username) } catch (e) { showToast(e.message) }
}

function askExert(t) { exertTarget.value = t }

async function confirmExert() {
  if (busy.value || !exertTarget.value) return
  busy.value = true
  const t = exertTarget.value
  try {
    const res = await gxExertGhost(props.username, t.id)
    showToast(`侵蚀 +${res.erosionDelta}% · 增速升至 ${res.erosionRate}` + (res.ghostified ? ' · 意识正在消散' : ''))
    exertTarget.value = null
    await load()
  } catch (e) { showToast(e.message) } finally { busy.value = false }
}

async function doSeal(t, state) {
  try {
    const res = await gxSealGhost(props.username, t.id, state)
    showToast(`「${t.name}」已${state}` + (res.balance ? ` · 平衡 ${res.balance.state}` : ''))
    await load()
  } catch (e) { showToast(e.message) }
}

onMounted(() => {
  window.addEventListener('scroll', onScroll, { passive: true })
  onScroll()
  load()
})
onUnmounted(() => window.removeEventListener('scroll', onScroll))
</script>

<style scoped>
/* ============================================================
   驭诡页风格：与委托 / 探索 / 诡物同源 —— 全屏铺底符文烟雾 /
   宣纸衬线字 / 朱砂火漆 / 符纸暗金 / 左对齐文字直浮背景
   ============================================================ */
.tame-board-page {
  --ex-bg: #06080b;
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
.tame-board-page ::selection { background: var(--ex-red); color: #fff; }
:global(html:has(.tame-board-page)), :global(body:has(.tame-board-page)) { overflow-x: hidden; }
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
  filter: brightness(1.18) contrast(1.06) saturate(.9); transform: scale(1.04);
  animation: mbZoom 40s ease-in-out infinite alternate;
}
@keyframes mbZoom { to { transform: scale(1.12) translateY(-1.2%); } }
.mb-shade {
  position: fixed; inset: 0; z-index: -2; pointer-events: none;
  background:
    linear-gradient(90deg, rgba(6, 8, 11, .72) 0%, rgba(6, 8, 11, .4) 36%, rgba(6, 8, 11, .12) 68%, rgba(6, 8, 11, .36) 100%),
    linear-gradient(180deg, rgba(6, 8, 11, .52) 0%, rgba(6, 8, 11, .12) 26%, rgba(6, 8, 11, .34) 64%, rgba(6, 8, 11, .86) 100%);
}
.mb-fog {
  position: fixed; inset: 0; z-index: -1; pointer-events: none; filter: blur(14px);
  background:
    radial-gradient(58% 36% at 18% 74%, rgba(200, 169, 106, .09), transparent 70%),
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
.ex-hero h1.tb-title {
  font-size: clamp(46px, 7.2vw, 96px); font-weight: 900; line-height: 1.02; letter-spacing: .04em;
  margin: 22px 0 6px; color: #f2ece0; text-shadow: 0 6px 60px rgba(0, 0, 0, .9);
}
.ex-hero h1.tb-title .g { color: var(--ex-red-b); text-shadow: 0 0 60px rgba(214, 59, 50, .45); }
.hero-en { font-family: var(--ex-latin); letter-spacing: .54em; font-size: clamp(11px, 1.3vw, 15px); color: #d6bc8a; margin: 4px 0 26px; }
.hero-lead { max-width: 620px; font-size: 16px; line-height: 2.05; color: #d3c9b6; }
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
.stat b.stat-warn { color: #ff8a80; }
.stat span { display: block; font-size: 12.5px; letter-spacing: .22em; color: var(--ex-muted); margin-top: 6px; }

/* 侵蚀增速警告：朱砂符纸封条 */
.growth-warn {
  display: flex; align-items: center; gap: 16px; margin-top: 24px; padding: 12px 18px;
  border: 1px dashed rgba(214, 59, 50, .4); border-left: 2px solid rgba(214, 59, 50, .9);
  background: linear-gradient(90deg, rgba(142, 29, 26, .2), rgba(200, 169, 106, .04));
}
.gw-mark {
  display: inline-flex; align-items: center; justify-content: center; flex-shrink: 0;
  width: 34px; height: 34px; font-family: var(--ex-brush); font-size: 20px; line-height: 1;
  color: #f3e7e4; background: rgba(142, 29, 26, .88); border: 1px solid rgba(214, 59, 50, .75); transform: rotate(-7deg);
}
.gw-body { display: flex; flex-direction: column; gap: 2px; }
.gw-body b { font-size: 14px; letter-spacing: .06em; color: #ff9a8f; font-weight: 700; }
.gw-body span { font-size: 12px; color: #bdb4a2; line-height: 1.7; }

/* ============================================================
   分区通用（全屏背景直透，文字左对齐浮于背景上）
   ============================================================ */
.ex-sec { position: relative; padding: 118px 0 110px; }
.s-puzzle { --acc: #c8a96a; }
.s-active { --acc: #d63b32; }
.s-sealed { --acc: #c8a96a; }
.s-assist { --acc: #d63b32; }
.sec-head { position: relative; margin-bottom: 44px; max-width: 880px; }
.sec-kicker {
  display: flex; align-items: center; gap: 14px; font-family: var(--ex-latin); font-size: 11.5px;
  letter-spacing: .4em; color: var(--acc); margin-bottom: 14px; flex-wrap: wrap;
}
.sec-kicker .cn { font-family: var(--ex-serif); letter-spacing: .2em; font-weight: 700; }
.sec-kicker::before { content: ""; width: 34px; height: 1px; background: currentColor; flex-shrink: 0; }
.sec-title { font-size: clamp(38px, 5.4vw, 74px); font-weight: 900; letter-spacing: .08em; line-height: 1.12; margin-bottom: 8px; color: var(--ex-paper); }
.s-puzzle .sec-title, .s-sealed .sec-title { text-shadow: 0 0 54px rgba(200, 169, 106, .28); }
.s-active .sec-title, .s-assist .sec-title { text-shadow: 0 0 60px rgba(214, 59, 50, .35); }
.sec-en { font-family: var(--ex-latin); letter-spacing: .42em; font-size: 11.5px; color: var(--ex-muted); margin-bottom: 20px; }
.sec-desc { font-size: 16px; line-height: 2.05; color: #c7bda9; max-width: 740px; }
.sec-desc strong { color: #f0e6d2; font-weight: 700; }
.ex-state-inline { font-size: 14px; letter-spacing: .16em; color: var(--ex-muted); padding: 34px 0; border: 1px dashed var(--ex-line); text-align: center; }

/* ---------- 灵异拼图 ---------- */
.puzzle-board { border: 1px solid rgba(200, 169, 106, .2); background: linear-gradient(180deg, rgba(16, 14, 12, .9), rgba(8, 7, 6, .95)); padding: 26px 28px; }
.puzzle-progress { display: flex; align-items: center; gap: 20px; flex-wrap: wrap; }
.puzzle-count { font-family: var(--ex-display); font-size: 32px; color: #f2ece0; letter-spacing: .06em; }
.puzzle-count i { font-style: normal; color: var(--ex-muted); font-size: 22px; margin: 0 4px; }
.puzzle-track { display: flex; gap: 9px; flex-wrap: wrap; flex: 1; }
.puzzle-slot {
  display: inline-flex; align-items: center; gap: 7px; padding: 7px 12px;
  border: 1px solid rgba(235, 227, 211, .14); font-size: 13px; letter-spacing: .1em; color: var(--ex-dim);
}
.puzzle-slot i { font-style: normal; color: var(--ex-muted); }
.puzzle-slot.lit { border-color: rgba(143, 184, 155, .6); color: var(--ex-green); background: rgba(143, 184, 155, .09); }
.puzzle-slot.lit i { color: var(--ex-green); }
.puzzle-perfect { font-size: 12px; letter-spacing: .12em; color: var(--ex-green); }
.balance-good, .balance-tip { margin-top: 14px; padding-top: 14px; border-top: 1px solid var(--ex-line); font-size: 13px; letter-spacing: .04em; }
.balance-good { color: var(--ex-green); }
.balance-tip { color: var(--ex-dim); }

/* ---------- 驾驭 / 封存卡片：卷宗火漆质感 ---------- */
.tame-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 22px; }
.tame-item {
  position: relative; display: flex; flex-direction: column; overflow: hidden;
  border: 1px solid rgba(200, 169, 106, .18); background: linear-gradient(180deg, rgba(18, 15, 12, .95), rgba(8, 7, 6, .97));
  padding: 24px 24px 20px; transition: transform .45s cubic-bezier(.2, .8, .2, 1), border-color .45s, box-shadow .45s;
}
.tame-item::before {
  content: ""; position: absolute; top: 0; left: 0; right: 0; height: 2px; opacity: .9;
  background: linear-gradient(90deg, transparent, rgba(200, 169, 106, .55), transparent);
}
.tame-item.er-高::before { background: linear-gradient(90deg, transparent, rgba(217, 154, 98, .75), transparent); }
.tame-item.er-极高::before { background: linear-gradient(90deg, transparent, #e0483e, transparent); box-shadow: 0 1px 10px rgba(224, 72, 62, .55); }
.tame-item.sealed::before { background: linear-gradient(90deg, transparent, rgba(125, 43, 53, .05), transparent); box-shadow: none; }
.tame-item:hover { transform: translateY(-6px); border-color: rgba(200, 169, 106, .55); box-shadow: 0 28px 60px -24px rgba(0, 0, 0, .95), 0 0 30px -16px rgba(200, 169, 106, .35); }
.t-top { display: flex; justify-content: space-between; align-items: center; gap: 10px; }
.t-idx { display: inline-flex; align-items: center; gap: 8px; font-family: var(--ex-latin); font-size: 10.5px; letter-spacing: .3em; color: var(--ex-gold); opacity: .9; }
.t-icon { font-size: 17px; letter-spacing: 0; }
.t-badges { display: flex; align-items: center; gap: 7px; flex-wrap: wrap; }
.rate-badge { font-size: 10px; padding: 2px 7px; border: 1px solid var(--ex-line); letter-spacing: .08em; color: var(--ex-dim); }
.rate-badge.er-高 { color: #d99a62; border-color: rgba(217, 154, 98, .5); }
.rate-badge.er-极高 { color: #ff8a80; border-color: rgba(214, 59, 50, .65); }
/* 火漆「印」字小印 */
.re-seal-mini {
  display: inline-flex; align-items: center; justify-content: center;
  width: 20px; height: 20px; font-family: var(--ex-brush); font-size: 13px; line-height: 1;
  color: #f3e7e4; background: rgba(142, 29, 26, .85); border: 1px solid rgba(214, 59, 50, .7);
  transform: rotate(-8deg); flex-shrink: 0;
}
.tame-item h3 { font-size: clamp(18px, 1.5vw, 22px); font-weight: 800; letter-spacing: .04em; margin: 16px 0 2px; color: #f2ece0; }
.t-meta { font-size: 11.5px; letter-spacing: .12em; color: var(--ex-muted); }
.t-ability { color: #d8cebb; font-size: 13px; margin-top: 14px; line-height: 1.75; }
.t-passive { color: var(--ex-muted); font-size: 11.5px; margin-top: 6px; line-height: 1.65; }
.t-stats { display: flex; gap: 18px; margin-top: 12px; padding-top: 10px; border-top: 1px solid var(--ex-line); font-size: 12px; color: var(--ex-dim); letter-spacing: .06em; }
.t-stats b { color: var(--ex-gold); font-family: var(--ex-display); font-weight: 700; font-size: 14px; margin-left: 3px; }
/* 禁忌：朱砂符纸封条 */
.t-taboo {
  position: relative; margin-top: 12px; padding: 9px 11px;
  border: 1px dashed rgba(214, 59, 50, .38); border-left: 2px solid rgba(214, 59, 50, .85);
  background: linear-gradient(90deg, rgba(142, 29, 26, .14), rgba(200, 169, 106, .04));
  color: #bdb4a2; font-size: 11.5px; line-height: 1.75;
}
.t-taboo span { display: block; margin-bottom: 3px; color: #e06a60; font-size: 10px; letter-spacing: .24em; }
.t-actions { display: flex; gap: 8px; margin-top: 16px; flex-wrap: wrap; }
.rl-btn {
  display: inline-flex; align-items: center; justify-content: center; padding: 8px 14px;
  font-family: var(--ex-serif); font-weight: 700; letter-spacing: .16em; font-size: 12px;
  border: 1px solid rgba(200, 169, 106, .32); cursor: pointer; background: transparent; color: var(--ex-paper); transition: .3s;
}
.rl-btn:hover:not(:disabled) { border-color: var(--ex-gold); background: rgba(200, 169, 106, .1); }
.rl-btn:disabled { opacity: .5; cursor: wait; }
.rl-btn-red { border-color: rgba(214, 59, 50, .55); color: #ff9a8f; }
.rl-btn-red:hover:not(:disabled) { border-color: var(--ex-red-b); background: rgba(142, 29, 26, .26); color: #fff; }

/* ---------- 辅助道具 ---------- */
.assist-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 16px; }
.assist-item {
  display: flex; align-items: center; gap: 14px; padding: 16px 18px;
  border: 1px solid rgba(200, 169, 106, .18); background: linear-gradient(180deg, rgba(18, 15, 12, .92), rgba(8, 7, 6, .95));
}
.assist-icon { font-size: 24px; flex-shrink: 0; }
.assist-info { flex: 1; display: flex; flex-direction: column; gap: 3px; }
.assist-info b { font-size: 14px; color: #f2ece0; font-weight: 700; letter-spacing: .06em; }
.assist-info span { font-size: 11.5px; color: var(--ex-muted); }
.assist-effect { color: var(--ex-green) !important; font-size: 11px !important; }
.assist-qty { letter-spacing: .14em; }
.assist-hint { margin-top: 20px; padding: 12px 16px; border-left: 2px solid rgba(200, 169, 106, .6); background: rgba(200, 169, 106, .05); font-size: 12.5px; line-height: 1.9; color: var(--ex-dim); }

/* ---------- 机密档案 / 动用确认弹层 ---------- */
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
.rl-modal-title { font-family: var(--ex-display); font-size: clamp(28px, 4vw, 42px); font-weight: 700; letter-spacing: .06em; color: #f2ece0; margin-bottom: 20px; }
.finish-target { color: var(--ex-gold); font-size: 14px; letter-spacing: .1em; margin: -10px 0 8px; }
.confirm-text { color: #d8cebb; font-size: 14px; letter-spacing: .04em; margin: 0 0 4px; }
.exert-warn {
  margin-top: 12px; padding: 14px 16px;
  border: 1px dashed rgba(214, 59, 50, .38); border-left: 2px solid rgba(214, 59, 50, .85);
  background: linear-gradient(90deg, rgba(142, 29, 26, .16), rgba(200, 169, 106, .04));
  color: #bdb4a2; font-size: 13px; line-height: 1.9; letter-spacing: .04em;
}
.exert-warn span { display: block; margin-bottom: 4px; color: #e06a60; font-size: 10.5px; letter-spacing: .24em; }
.rl-modal-actions { display: flex; justify-content: flex-end; gap: 10px; margin-top: 24px; }

@media (max-width: 1080px) {
  .laws { grid-template-columns: 1fr; }
  .law { border-right: 0; border-bottom: 1px solid var(--ex-line); padding: 14px 0; }
  .law:not(:first-child) { padding-left: 0; }
  .law:last-child { border-bottom: 0; }
  .tame-grid, .assist-grid { grid-template-columns: repeat(2, 1fr); }
}
@media (max-width: 700px) {
  .stats { grid-template-columns: repeat(2, 1fr); }
  .stat:nth-child(2) { border-right: 0; }
  .stat:nth-child(-n+2) { border-bottom: 1px solid var(--ex-line); }
  .stat:nth-child(3) { padding-left: 0; }
  .tame-grid, .assist-grid { grid-template-columns: 1fr; }
}
</style>
