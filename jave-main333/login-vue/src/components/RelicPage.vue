<template>
  <div class="relic-explore-page">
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
      <SectNav active="relic" :username="username" @nav="k => emit('nav', k)" @logout="emit('logout')" />
    </div>

    <main class="ex-container ex-main">
      <!-- ================= HERO ================= -->
      <section class="ex-hero" id="top">
        <img class="ex-hero-bg" :src="heroBg" alt="" aria-hidden="true">
        <div class="ex-hero-shade" aria-hidden="true"></div>
        <div class="ex-hero-fog" aria-hidden="true"></div>

        <div class="hero-eyebrow-row">
          <div class="eyebrow">MYSTERY REVIVAL · SEALED RELIC ARCHIVE</div>
          <div class="hero-wallet">
            <span>驾驭 <b>{{ balance.activeCount || 0 }} / {{ data.maxActive || 3 }}</b></span>
            <span>仓库 <b>{{ data.used || 0 }} / {{ data.capacity }}</b></span>
          </div>
        </div>
        <h1 class="re-title">诡<span class="g">物</span></h1>
        <div class="hero-en">CURSED RELICS · SEAL &amp; CONTAIN</div>
        <p class="hero-lead">驾驭诡物可获得力量，侵蚀与灵异平衡从未停止。每一件被收容的诡器都有它的规则与代价——力量与你之间，始终隔着一线之隔。</p>
        <div class="laws">
          <div class="law" v-for="(l, i) in laws" :key="i">
            <b>IRON LAW · 0{{ i + 1 }}</b>
            <span>{{ l }}</span>
          </div>
        </div>

        <!-- 数字统计 -->
        <div class="stats">
          <div class="stat"><b>{{ balance.activeCount || 0 }}<i> / {{ data.maxActive || 3 }}</i></b><span>驾驭中</span></div>
          <div class="stat"><b>{{ data.used || 0 }}<i> / {{ data.capacity }}</i></b><span>仓库占用</span></div>
          <div class="stat"><b>{{ balance.restrainPairs || 0 }}</b><span>制衡对</span></div>
          <div class="stat"><b>+{{ balance.growthPerTurn || 0 }}%</b><span>每回合侵蚀</span></div>
        </div>
        <p class="stat-note">灵异平衡由多件诡物的属性互相牵制决定：制衡生效可延缓鬼化，属性冲突则侵蚀爆发。</p>

        <!-- 分区入口 -->
        <div class="portals">
          <button
            v-for="z in zones" :key="z.key" type="button"
            class="portal" :class="{ on: activeZone === z.key }" :data-acc="z.acc"
            @click="goZone(z.key)"
          >
            <div class="p-top"><span>{{ z.no }} / {{ z.en }}</span><span class="p-cn">{{ z.cn }}</span></div>
            <h3>{{ z.label }}</h3>
            <p>{{ z.desc }}</p>
            <div class="p-foot">
              <span>{{ z.foot }}</span>
              <span class="p-go">查看 →</span>
            </div>
          </button>
        </div>
      </section>

      <!-- 获取途径：说明诡物并非凭空获得 -->
      <section class="acq-strip">
        <div class="acq-head"><span class="cn">源</span><b>诡物获取途径</b><span class="sub">力量必有来源，也必有代价</span></div>
        <div class="acq-grid">
          <div v-for="(a, i) in acquisitions" :key="i">
            <b>{{ a.title }}</b><span>{{ a.desc }}</span>
          </div>
        </div>
      </section>

      <!-- ================= 壹 · 驾驭中 ================= -->
      <section v-if="activeZone === 'active'" key="active" class="ex-sec s-active">
        <div class="ex-sec-bg ex-active-bg" aria-hidden="true"><img :src="activeBg" alt=""></div>
        <div class="giant-num" aria-hidden="true">壹<em class="gn-seal">镇</em></div>
        <header class="sec-head">
          <div class="sec-kicker"><span class="cn">壹</span><span>SECTION 01 · IN CONTROL</span></div>
          <h2 class="sec-title">驾驭中</h2>
          <div class="sec-en">WIELDED RELICS · BALANCE IN MOTION</div>
          <p class="sec-desc">同时最多驾驭 <strong>{{ data.maxActive || 3 }}</strong> 件诡物。多诡互相制衡可延缓侵蚀，属性冲突则会令平衡濒临崩坏——谨慎切换，量力而行。</p>
          <div class="chips">
            <span class="chip">当前平衡 · {{ balance.state }}</span>
            <span class="chip">制衡对 · {{ balance.restrainPairs || 0 }}</span>
            <span class="chip">冲突对 · {{ balance.conflictPairs || 0 }}</span>
          </div>
        </header>

        <div class="balance-state-box" :class="'bal-' + balance.state">
          <span class="bs-caption">当前灵异平衡</span>
          <b class="bs-word">{{ balance.state }}</b>
          <p v-if="data.conflict" class="balance-warn">平衡濒临崩坏：侵蚀增速显著提升，请封存属性冲突的诡物。</p>
          <p v-else-if="balance.restrainPairs > 0" class="balance-good">制衡生效：诡物间互相牵制，侵蚀增速被压低。</p>
          <p v-else class="balance-note">尚未形成制衡：留意诡物间的属性相冲。</p>
        </div>

        <p v-if="!data.active?.length" class="ex-state-inline">当前未驾驭任何诡物</p>
        <div v-else class="relic-grid">
          <article v-for="(r, idx) in data.active" :key="r.id" class="relic-item" :class="['er-line-' + r.erosionRate]">
            <div class="r-top">
              <span class="r-idx">SEAL NO.{{ String(idx + 1).padStart(2, '0') }}</span>
              <div class="r-badges">
                <span v-if="r.element" class="r-element">{{ r.element }}</span>
                <span class="r-balance" :class="'bal-' + r.balance">{{ r.balance }}</span>
                <span class="re-seal-mini" aria-hidden="true">封</span>
              </div>
            </div>
            <h3>{{ r.name }}</h3>
            <p class="r-ability">{{ r.ability || '未知' }}</p>
            <div class="r-metrics">
              <span>侵蚀增速 <b :class="'rate-' + r.erosionRate">{{ r.erosionRate }}</b></span>
              <span>平衡适配 <b>{{ r.balance }}</b></span>
            </div>
            <p class="r-taboo"><span>禁忌</span>{{ r.rules || '规则尚未完全破译，请谨慎使用。' }}</p>
            <div class="r-actions">
              <button type="button" class="rl-btn" @click="openRules(r)">规则详情</button>
              <button type="button" class="rl-btn" @click="doStore(r, '封存')">解除驾驭</button>
              <button type="button" class="rl-btn rl-btn-red" @click="doStore(r, '仓库')">存入仓库</button>
            </div>
          </article>
        </div>
      </section>

      <!-- ================= 贰 · 诡物仓库 ================= -->
      <section v-if="activeZone === 'warehouse'" key="warehouse" class="ex-sec s-warehouse">
        <div class="ex-sec-bg ex-warehouse-bg" aria-hidden="true"><img :src="warehouseBg" alt=""></div>
        <div class="giant-num" aria-hidden="true">贰<em class="gn-seal">封</em></div>
        <header class="sec-head">
          <div class="sec-kicker"><span class="cn">贰</span><span>SECTION 02 · WAREHOUSE</span></div>
          <h2 class="sec-title">诡物仓库</h2>
          <div class="sec-en">CONTAINMENT VAULT · SEALED RELICS</div>
          <p class="sec-desc">封存的诡器静静陈列于此。它们不再侵蚀你，却仍在等待下一次被取出——<strong>切换驾驭</strong>之前，请确认自己承受得起它的规则。</p>
          <div class="chips">
            <span class="chip">容量 · {{ data.used || 0 }} / {{ data.capacity }}</span>
            <span class="chip" :class="{ 'chip-red': data.full }">{{ data.full ? '仓库已满' : '可继续存入' }}</span>
          </div>
        </header>

        <div class="capacity-row">
          <div class="capacity-bar"><div class="capacity-fill" :style="{ width: capacityPct + '%' }"></div></div>
          <span class="capacity-num">{{ capacityPct }}%</span>
        </div>
        <p v-if="data.full" class="warn-text">仓库已达容量上限，无法继续存入</p>

        <p v-if="!data.warehouse?.length" class="ex-state-inline">仓库空无一物</p>
        <div v-else class="relic-grid">
          <article v-for="(r, idx) in data.warehouse" :key="r.id" class="relic-item" :class="['er-line-' + r.erosionRate]">
            <div class="r-top">
              <span class="r-idx">SEAL NO.{{ String(idx + 1).padStart(2, '0') }}</span>
              <div class="r-badges">
                <span v-if="r.element" class="r-element">{{ r.element }}</span>
                <span class="r-state">{{ r.state }}</span>
              </div>
            </div>
            <h3>{{ r.name }}</h3>
            <p class="r-ability">{{ r.ability || '未知' }}</p>
            <div class="r-metrics">
              <span>侵蚀增速 <b :class="'rate-' + r.erosionRate">{{ r.erosionRate }}</b></span>
              <span>平衡适配 <b>{{ r.balance }}</b></span>
            </div>
            <p class="r-taboo"><span>禁忌</span>{{ r.rules || '规则尚未完全破译，请谨慎使用。' }}</p>
            <div class="r-actions">
              <button type="button" class="rl-btn" @click="openRules(r)">规则详情</button>
              <button type="button" class="rl-btn rl-btn-red" @click="doSwitch(r)">切换驾驭</button>
            </div>
          </article>
        </div>
      </section>

      <!-- 机密文档弹层 -->
      <div v-if="ruleDetail" class="rl-overlay" @click.self="ruleDetail = null">
        <div class="rl-modal classified">
          <button class="rl-modal-close" @click="ruleDetail = null" aria-label="关闭">×</button>
          <div class="classified-mark">机密 · 仅限调查员本人</div>
          <div class="fm-top">CURSED RELIC · CONFIDENTIAL FILE</div>
          <h3 class="rl-modal-title">{{ ruleDetail.name }}</h3>
          <dl class="rl-desc">
            <dt>能力</dt><dd>{{ ruleDetail.ability }}</dd>
            <dt>灵异属性</dt><dd>{{ ruleDetail.element || '未知' }}</dd>
            <dt>侵蚀增速</dt><dd>{{ ruleDetail.erosionRate }}</dd>
            <dt>灵异平衡</dt><dd>{{ ruleDetail.balance }}</dd>
            <dt>当前状态</dt><dd>{{ ruleDetail.state }}</dd>
          </dl>
          <div class="rl-content">{{ ruleDetail.rules || '（规则尚未完全破译，使用时请格外小心）' }}</div>
          <div class="rl-modal-actions"><button type="button" class="rl-btn" @click="ruleDetail = null">关闭档案</button></div>
        </div>
      </div>
    </main>
  </div>
</template>

<script setup>
import { computed, onMounted, onUnmounted, ref } from 'vue'
import SectNav from './SectNav.vue'
import { useToast } from '../composables/useToast'
import { gxRelics, gxSwitchRelic, gxStoreRelic, gxRelicDetail } from '../api/gx'
import heroBg from '../assets/relic-hero.jpg'
import activeBg from '../assets/relic-active.jpg'
import warehouseBg from '../assets/relic-warehouse.jpg'

const props = defineProps({ username: { type: String, required: true } })
const emit = defineEmits(['nav', 'logout'])
const { showToast } = useToast()

const laws = [
  '诡物可被驾驭，却无法被真正占有——力量总有代价。',
  '多件诡物属性相冲时，侵蚀会成倍加速，直至平衡崩坏。',
  '规则未完全破译之前，切勿在无人处轻易驱动它。'
]
const zones = [
  { key: 'active', no: '01', en: 'IN CONTROL', cn: '壹', acc: 'grey', label: '驾驭中', desc: '与诡物订立平衡，借取其力量，同时承受侵蚀。', foot: '当前平衡 · 制衡与冲突' },
  { key: 'warehouse', no: '02', en: 'WAREHOUSE', cn: '贰', acc: 'red', label: '诡物仓库', desc: '封存暂不驾驭的诡器，静候下一次取舍。', foot: '封存容量 · 随时切换' }
]
const acquisitions = [
  { title: '鬼域拾取', desc: '发现并回收封印诡器' },
  { title: '破译制衡', desc: '在规则窗口期内完成驾驭' },
  { title: '积分兑换', desc: '兑换官方登记收容物' },
  { title: '旧收容点', desc: '探索废弃设施遗留诡物' },
  { title: '危险交易', desc: '与有意识诡异交换' }
]

const data = ref({ active: [], warehouse: [], capacity: 5, used: 0, full: false, conflict: false, maxActive: 3, balance: {} })
const ruleDetail = ref(null)
const activeZone = ref('active')
const progress = ref(0)
const balance = computed(() => data.value.balance || {})

const capacityPct = computed(() => {
  const cap = data.value.capacity || 5
  return Math.min(100, Math.round(((data.value.used || 0) / cap) * 100))
})

/* 飘灰粒子 */
const ash = Array.from({ length: 16 }, (_, i) => ({
  left: (i * 37 + 8) % 100,
  size: 2 + ((i * 5) % 3),
  dur: 12 + ((i * 7) % 12),
  delay: -((i * 3) % 18),
  dx: ((i % 5) - 2) * 26
}))

async function load() {
  try { data.value = await gxRelics(props.username) } catch (e) { showToast(e.message) }
}
async function doSwitch(r) {
  try {
    const res = await gxSwitchRelic(props.username, r.id)
    showToast(`已驾驭「${r.name}」${res.erosionAdd ? ` · 侵蚀 +${res.erosionAdd}%` : ''}`)
    await load()
  } catch (e) { showToast(e.message) }
}
async function doStore(r, state) {
  try {
    await gxStoreRelic(props.username, r.id, state)
    showToast(`「${r.name}」已${state}`)
    await load()
  } catch (e) { showToast(e.message) }
}
async function openRules(r) {
  try { ruleDetail.value = await gxRelicDetail(props.username, r.id) } catch (e) { showToast(e.message) }
}

function onScroll() {
  const doc = document.documentElement
  const max = doc.scrollHeight - doc.clientHeight
  progress.value = max > 0 ? Math.min(1, Math.max(0, window.scrollY / max)) : 0
}
function goZone(key) {
  activeZone.value = key
  window.scrollTo({ top: 0, behavior: 'smooth' })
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
   诡物页风格：与探索页同源而异调 ——
   墨青黑底 / 幽青诡气 / 朱砂封印 / 符纸暗金 / 书法镇封符印
   ============================================================ */
.relic-explore-page {
  --ex-bg: #040708;
  --ex-paper: #dfe5df;
  --ex-dim: #a9b4ae;
  --ex-muted: #6f7d77;
  --ex-red: #8e1d1a;          /* 朱砂暗红（封印/禁忌） */
  --ex-red-b: #d63b32;        /* 朱砂亮红 */
  --ex-cyan: #5fbfae;         /* 幽青诡气（主点缀） */
  --ex-cyan-b: #9bf3dd;       /* 幽青荧光 */
  --ex-talisman: #c8b07a;     /* 符纸暗金 */
  --ex-line: rgba(176, 208, 198, .14);
  --ex-green: #6fd8b6;
  --ex-gold: #c8b07a;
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
}
.relic-explore-page ::selection { background: var(--ex-red); color: #fff; }
:global(html:has(.relic-explore-page)), :global(body:has(.relic-explore-page)) { overflow-x: hidden; }
.ex-container { width: min(1240px, calc(100% - 48px)); margin: 0 auto; position: relative; z-index: 2; }
.ex-topnav { padding-top: 14px; position: relative; z-index: 20; }
.ex-topnav :deep(.navbar) { border-bottom-color: var(--ex-line); }
.ex-topnav :deep(.nav-title) { color: var(--ex-paper); }
.ex-topnav :deep(.nav-links li.active) { color: var(--ex-paper); }
.ex-topnav :deep(.nav-links li.active::after) { background: var(--ex-cyan); }
.ex-main { padding-bottom: 40px; }

/* ---------- 全局质感 ---------- */
.ex-progress {
  position: fixed; top: 0; left: 0; right: 0; height: 2px; z-index: 46;
  background: linear-gradient(90deg, var(--ex-red), var(--ex-cyan));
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
  background: radial-gradient(ellipse at 50% 45%, transparent 52%, rgba(0, 0, 0, .52) 100%);
}
.ex-ash { position: fixed; inset: 0; z-index: 44; pointer-events: none; overflow: hidden; }
.ex-ash i {
  position: absolute; bottom: -12px; border-radius: 50%;
  background: rgba(155, 243, 221, .55); filter: blur(.6px); box-shadow: 0 0 6px rgba(95, 191, 174, .5);
  animation-name: ashUp; animation-timing-function: linear; animation-iteration-count: infinite; opacity: 0;
}
@keyframes ashUp {
  0% { transform: translate(0, 0); opacity: 0; }
  10% { opacity: .75; }
  85% { opacity: .35; }
  100% { transform: translate(var(--dx, 20px), -105vh); opacity: 0; }
}

/* ============================================================
   HERO
   ============================================================ */
.ex-hero { position: relative; isolation: isolate; padding: 54px 0 30px; overflow: hidden; }
.ex-hero::before {
  content: ""; position: absolute; left: 50%; top: -130px; width: 100vw; height: calc(100% + 130px);
  transform: translateX(-50%); z-index: -2; pointer-events: none;
  background:
    radial-gradient(58% 56% at 22% 20%, rgba(95, 191, 174, .14), transparent 70%),
    radial-gradient(46% 42% at 82% 30%, rgba(142, 29, 26, .14), transparent 70%),
    linear-gradient(180deg, #070b0c 0%, #040708 100%);
}
.ex-hero-bg {
  position: absolute; inset: 0; width: 100%; height: 100%; object-fit: cover;
  object-position: center 22%; z-index: -1; pointer-events: none;
  filter: brightness(.82) contrast(1.12) saturate(.72) hue-rotate(-14deg); transform: scale(1.05);
  animation: exHeroZoom 28s ease-in-out infinite alternate;
}
@keyframes exHeroZoom { to { transform: scale(1.13) translateY(-1.4%); } }
.ex-hero-shade {
  position: absolute; inset: 0; z-index: -1; pointer-events: none;
  background:
    linear-gradient(90deg, rgba(4, 7, 8, .92) 0%, rgba(4, 7, 8, .64) 30%, rgba(4, 7, 8, .08) 62%, rgba(4, 7, 8, .42) 100%),
    linear-gradient(180deg, rgba(4, 7, 8, .82) 0%, rgba(4, 7, 8, .1) 22%, rgba(4, 7, 8, .14) 50%, rgba(4, 7, 8, .95) 90%, #040708 100%);
}
.ex-hero-fog {
  position: absolute; inset: 0; z-index: -1; pointer-events: none; filter: blur(12px);
  background:
    radial-gradient(60% 38% at 20% 80%, rgba(95, 191, 174, .12), transparent 70%),
    radial-gradient(50% 34% at 80% 90%, rgba(142, 29, 26, .1), transparent 70%);
  animation: exFogMove 18s ease-in-out infinite alternate;
}
@keyframes exFogMove { to { transform: translateX(4%) translateY(-2%) scale(1.06); } }
.hero-eyebrow-row { display: flex; align-items: center; justify-content: space-between; gap: 16px; flex-wrap: wrap; }
.eyebrow { display: flex; align-items: center; gap: 14px; font-family: var(--ex-latin); font-size: 11.5px; letter-spacing: .4em; color: #bfccc6; }
.eyebrow::before { content: ""; width: 44px; height: 1px; background: var(--ex-cyan); flex-shrink: 0; }
.hero-wallet { display: flex; align-items: center; gap: 18px; font-size: 12px; letter-spacing: .16em; color: var(--ex-muted); }
.hero-wallet b { color: var(--ex-paper); font-weight: 600; margin-left: 6px; font-size: 13px; }
.ex-hero h1.re-title {
  font-size: clamp(46px, 7.2vw, 96px); font-weight: 900; line-height: 1.02; letter-spacing: .04em;
  margin: 22px 0 6px; color: #eef3ee; text-shadow: 0 6px 60px rgba(0, 0, 0, .9);
}
.ex-hero h1.re-title .g { color: var(--ex-red-b); text-shadow: 0 0 60px rgba(214, 59, 50, .45); }
.hero-en { font-family: var(--ex-latin); letter-spacing: .54em; font-size: clamp(11px, 1.3vw, 15px); color: #9fd9cd; margin: 4px 0 26px; }
.hero-lead { max-width: 580px; font-size: 16px; line-height: 2.05; color: #c7c2b6; }
.laws { display: grid; grid-template-columns: repeat(3, 1fr); gap: 0; border-top: 1px solid var(--ex-line); border-bottom: 1px solid var(--ex-line); margin: 34px 0 0; }
.law { padding: 22px 26px 22px 0; border-right: 1px solid var(--ex-line); }
.law:not(:first-child) { padding-left: 26px; }
.law:last-child { border-right: 0; }
.law b { display: block; font-family: var(--ex-latin); font-size: 9.5px; letter-spacing: .3em; color: var(--ex-cyan); font-weight: 600; margin-bottom: 10px; }
.law span { font-size: 15px; letter-spacing: .08em; font-weight: 600; white-space: nowrap; color: var(--ex-paper); }

/* 数字统计 */
.stats { display: grid; grid-template-columns: repeat(4, 1fr); border-top: 1px solid var(--ex-line); border-bottom: 1px solid var(--ex-line); margin: 36px 0 0; }
.stat { padding: 22px 24px; border-right: 1px solid var(--ex-line); }
.stat:first-child { padding-left: 0; }
.stat:last-child { border-right: 0; }
.stat b { display: block; font-family: var(--ex-display); font-size: 42px; line-height: 1.1; color: #f2eee4; letter-spacing: .04em; font-weight: 400; }
.stat b i { font-style: normal; font-size: 20px; color: var(--ex-muted); }
.stat span { display: block; font-size: 12.5px; letter-spacing: .22em; color: var(--ex-muted); margin-top: 6px; }
.stat-note { font-size: 12.5px; color: #77726a; margin: 14px 0 0; letter-spacing: .05em; line-height: 1.9; }

/* 分区入口 */
.portals { display: grid; grid-template-columns: repeat(2, 1fr); gap: 20px; margin-top: 40px; }
.portal {
  position: relative; text-align: left; cursor: pointer; overflow: hidden;
  border: 1px solid var(--ex-line); background: linear-gradient(180deg, rgba(20, 20, 19, .92), rgba(10, 10, 10, .94));
  padding: 24px 26px 20px; color: inherit; font-family: inherit;
  transition: transform .45s cubic-bezier(.2, .8, .2, 1), border-color .45s, box-shadow .45s;
}
.portal::before { content: ""; position: absolute; left: 0; top: 0; right: 0; height: 1px; opacity: 0; transition: opacity .45s; background: linear-gradient(90deg, transparent, rgba(155, 243, 221, .6), transparent); }
.portal:hover { transform: translateY(-6px); border-color: rgba(95, 191, 174, .5); box-shadow: 0 28px 60px -24px rgba(0, 0, 0, .95), 0 0 34px -18px rgba(95, 191, 174, .35); }
.portal:hover::before { opacity: 1; }
.portal.on { border-color: rgba(95, 191, 174, .6); }
.portal[data-acc="red"].on { border-color: rgba(214, 59, 50, .6); }
.portal .p-top { display: flex; justify-content: space-between; align-items: center; font-family: var(--ex-latin); font-size: 11.5px; letter-spacing: .3em; color: #6f7d77; }
.portal .p-cn { font-family: var(--ex-serif); font-size: 15px; color: var(--ex-paper); letter-spacing: .2em; }
.portal h3 { font-size: clamp(22px, 2.2vw, 30px); font-weight: 800; letter-spacing: .06em; margin: 18px 0 8px; color: #eef3ee; }
.portal p { font-size: 13.5px; line-height: 1.9; color: #a4b0aa; }
.portal .p-foot { display: flex; justify-content: space-between; align-items: center; margin-top: 18px; padding-top: 13px; border-top: 1px dashed rgba(155, 243, 221, .16); font-size: 12px; letter-spacing: .12em; color: #8a9892; }
.portal .p-go { color: var(--ex-paper); letter-spacing: .2em; transition: .3s; }
.portal:hover .p-go { color: var(--ex-cyan-b); }

/* 获取途径条 */
.acq-strip { padding: 62px 0 10px; }
.acq-head { display: flex; align-items: center; gap: 14px; margin-bottom: 22px; }
.acq-head .cn { font-family: var(--ex-serif); font-size: 20px; font-weight: 700; color: var(--ex-cyan); letter-spacing: .1em; }
.acq-head b { font-size: 18px; letter-spacing: .14em; color: var(--ex-paper); font-weight: 700; }
.acq-head .sub { font-size: 12.5px; letter-spacing: .16em; color: var(--ex-muted); margin-left: auto; }
.acq-grid { display: grid; grid-template-columns: repeat(5, 1fr); gap: 12px; }
.acq-grid > div { display: flex; flex-direction: column; gap: 6px; padding: 16px 14px; border: 1px solid var(--ex-line); background: rgba(255, 255, 255, .02); }
.acq-grid b { color: var(--ex-paper); font-size: 13.5px; font-weight: 700; letter-spacing: .08em; }
.acq-grid span { color: #8d887d; font-size: 11.5px; line-height: 1.7; }

/* ============================================================
   分区通用
   ============================================================ */
.ex-sec { position: relative; padding: 120px 0 110px; overflow: hidden; isolation: isolate; --acc: #d9d5c9; }
.s-active { --acc: #7fd8c6; }
.s-warehouse { --acc: #d63b32; }
.ex-sec::before {
  content: ""; position: absolute; top: 0; bottom: 0; left: 50%; width: 100vw;
  transform: translateX(-50%); z-index: -2; pointer-events: none; background: var(--ex-bg);
}
.ex-sec-bg {
  position: absolute; top: 0; bottom: 0; left: 50%; width: 100vw;
  transform: translateX(-50%); z-index: -2; pointer-events: none; overflow: hidden;
}
.ex-sec-bg img { width: 100%; height: 100%; object-fit: cover; display: block; }
.ex-sec-bg::after { content: ""; position: absolute; inset: 0; pointer-events: none; }
/* 壹 · 驾驭中：幽暗门洞（全屏铺底 + 提亮，保留幽青灵异氛围） */
.ex-active-bg img {
  object-position: center 46%; opacity: .62;
  filter: grayscale(.35) sepia(.16) hue-rotate(115deg) contrast(1.06) brightness(.96);
  transform: scale(1.03); animation: exHeroZoom 34s ease-in-out infinite alternate;
}
.ex-active-bg::after {
  background:
    linear-gradient(180deg, rgba(4, 8, 9, .66) 0%, rgba(4, 8, 9, .18) 26%, rgba(4, 8, 9, .34) 66%, #040708 100%);
}
/* 贰 · 诡物仓库：货架与娃娃（全屏铺底 + 提亮，保留朱砂封存氛围） */
.ex-warehouse-bg img {
  object-position: center 54%; opacity: .64;
  filter: grayscale(.32) sepia(.2) hue-rotate(-32deg) contrast(1.05) brightness(.94);
  transform: scale(1.03); animation: exHeroZoom 34s ease-in-out infinite alternate;
}
.ex-warehouse-bg::after {
  background:
    linear-gradient(180deg, rgba(9, 4, 4, .6) 0%, rgba(9, 4, 4, .16) 26%, rgba(9, 4, 4, .36) 66%, #040708 100%);
}
/* 巨型水印：与探索页可探索鬼域/鬼当铺一致的横排淡数字，旁缀小印章 */
.giant-num {
  position: absolute; right: -14px; top: -52px; z-index: -1; pointer-events: none; user-select: none;
  display: flex; align-items: flex-start; gap: 10px;
  font-family: var(--ex-display); font-size: clamp(150px, 21vw, 300px); font-weight: 900; line-height: 1;
  color: rgba(223, 229, 223, .04); letter-spacing: 0;
}
.giant-num .gn-seal {
  display: inline-flex; align-items: center; justify-content: center; font-style: normal;
  font-family: var(--ex-brush); font-size: clamp(18px, 2vw, 28px); line-height: 1;
  width: clamp(34px, 3.6vw, 48px); height: clamp(34px, 3.6vw, 48px); margin-top: 26px;
  color: rgba(214, 59, 50, .5); border: 2px solid rgba(214, 59, 50, .38);
  transform: rotate(-7deg);
}
.s-warehouse .giant-num { color: rgba(214, 59, 50, .055); }
.s-warehouse .giant-num .gn-seal { color: rgba(95, 191, 174, .45); border-color: rgba(95, 191, 174, .35); }

.sec-head { position: relative; margin-bottom: 44px; max-width: 880px; }
.sec-kicker {
  display: flex; align-items: center; gap: 14px; font-family: var(--ex-latin); font-size: 11.5px;
  letter-spacing: .4em; color: var(--acc); margin-bottom: 14px; flex-wrap: wrap;
}
.sec-kicker .cn { font-family: var(--ex-serif); letter-spacing: .2em; font-weight: 700; }
.sec-kicker::before { content: ""; width: 34px; height: 1px; background: currentColor; flex-shrink: 0; }
.sec-title { font-size: clamp(38px, 5.4vw, 74px); font-weight: 900; letter-spacing: .08em; line-height: 1.12; margin-bottom: 8px; color: var(--ex-paper); }
.s-active .sec-title { text-shadow: 0 0 54px rgba(95, 191, 174, .28); }
.s-warehouse .sec-title { text-shadow: 0 0 60px rgba(214, 59, 50, .35); }
.sec-en { font-family: var(--ex-latin); letter-spacing: .42em; font-size: 11.5px; color: var(--ex-muted); margin-bottom: 20px; }
.sec-desc { font-size: 16px; line-height: 2.05; color: #b2beb8; max-width: 740px; }
.sec-desc strong { color: #e2ece6; font-weight: 700; }
.chips { display: flex; flex-wrap: wrap; gap: 10px; margin-top: 22px; }
.chip { font-size: 12.5px; letter-spacing: .16em; padding: 6px 14px; border: 1px solid rgba(155, 243, 221, .22); color: #b2beb8; background: rgba(95, 191, 174, .03); }
.chip-red { border-color: rgba(214, 59, 50, .5); color: #ff9a8f; }
.ex-state-inline { font-size: 14px; letter-spacing: .16em; color: var(--ex-muted); padding: 34px 0; border: 1px dashed var(--ex-line); text-align: center; }

/* 灵异平衡状态盒 */
.balance-state-box { display: flex; align-items: baseline; gap: 16px; flex-wrap: wrap; padding: 18px 22px; margin-bottom: 34px; border: 1px solid var(--ex-line); border-left: 2px solid var(--ex-muted); background: rgba(255, 255, 255, .02); }
.balance-state-box.bal-稳定 { border-left-color: var(--ex-green); }
.balance-state-box.bal-波动 { border-left-color: var(--ex-gold); }
.balance-state-box.bal-临界 { border-left-color: #ffb347; }
.balance-state-box.bal-失控 { border-left-color: var(--ex-red-b); }
.bs-caption { font-size: 11.5px; letter-spacing: .24em; color: var(--ex-muted); }
.bs-word { font-family: var(--ex-display); font-size: 26px; font-weight: 700; letter-spacing: .16em; color: var(--ex-paper); }
.balance-warn, .balance-good, .balance-note { flex-basis: 100%; font-size: 12.5px; letter-spacing: .08em; margin-top: 2px; }
.balance-warn { color: #ff8a80; }
.balance-good { color: var(--ex-green); }
.balance-note { color: var(--ex-muted); }

/* 容量条 */
.capacity-row { display: flex; align-items: center; gap: 16px; margin: -14px 0 32px; }
.capacity-bar { flex: 1; height: 4px; background: rgba(255, 255, 255, .06); overflow: hidden; }
.capacity-fill { height: 100%; background: linear-gradient(90deg, var(--ex-red), var(--ex-cyan)); transition: width .4s ease; }
.capacity-num { font-family: var(--ex-latin); font-size: 13px; letter-spacing: .1em; color: var(--ex-muted); }
.warn-text { color: #ff9a8f; font-size: 12.5px; letter-spacing: .1em; margin: -20px 0 28px; }

/* 诡物卡片网格：封存柜质感 + 符箓四角 + 朱砂封条 */
.relic-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 22px; }
.relic-item {
  position: relative; display: flex; flex-direction: column; overflow: hidden;
  border: 1px solid rgba(155, 243, 221, .16); background: linear-gradient(180deg, rgba(12, 19, 19, .95), rgba(6, 9, 10, .97));
  padding: 24px 24px 20px; transition: transform .45s cubic-bezier(.2, .8, .2, 1), border-color .45s, box-shadow .45s;
}
/* 顶部朱砂封条 / 侵蚀等级线 */
.relic-item::before {
  content: ""; position: absolute; top: 0; left: 0; right: 0; height: 2px; opacity: .9;
  background: linear-gradient(90deg, transparent, rgba(95, 191, 174, .5), transparent);
}
.relic-item.er-line-中::before { background: linear-gradient(90deg, transparent, rgba(200, 176, 122, .6), transparent); }
.relic-item.er-line-高::before { background: linear-gradient(90deg, transparent, rgba(214, 59, 50, .8), transparent); }
.relic-item.er-line-极高::before { background: linear-gradient(90deg, transparent, #e0483e, transparent); box-shadow: 0 1px 10px rgba(224, 72, 62, .55); }
.relic-item:hover { transform: translateY(-6px); border-color: rgba(155, 243, 221, .5); box-shadow: 0 28px 60px -24px rgba(0, 0, 0, .95), 0 0 30px -16px rgba(95, 191, 174, .4); }
.r-top { display: flex; justify-content: space-between; align-items: center; gap: 10px; }
.r-idx { font-family: var(--ex-latin); font-size: 10.5px; letter-spacing: .3em; color: var(--ex-talisman); opacity: .85; }
.r-badges { display: flex; align-items: center; gap: 8px; }
.r-element { font-size: 10.5px; letter-spacing: .12em; color: #8fc7c9; border: 1px solid rgba(95, 191, 174, .45); padding: 2px 8px; }
.r-balance, .r-state { font-size: 11px; letter-spacing: .14em; padding: 2px 9px; border: 1px solid var(--ex-line); color: #b2beb8; white-space: nowrap; }
.r-balance.bal-稳定 { color: var(--ex-green); border-color: rgba(111, 216, 182, .4); }
.r-balance.bal-波动 { color: var(--ex-gold); border-color: rgba(200, 176, 122, .45); }
.r-balance.bal-临界 { color: #ffb347; border-color: rgba(255, 179, 71, .45); }
.r-balance.bal-失控 { color: #ff8a80; border-color: rgba(214, 59, 50, .5); }
/* 朱砂「封」字小印 */
.re-seal-mini {
  display: inline-flex; align-items: center; justify-content: center;
  width: 20px; height: 20px; font-family: var(--ex-brush); font-size: 13px; line-height: 1;
  color: #f3e7e4; background: rgba(142, 29, 26, .85); border: 1px solid rgba(214, 59, 50, .7);
  transform: rotate(-8deg); flex-shrink: 0;
}
.relic-item h3 { font-size: clamp(18px, 1.5vw, 22px); font-weight: 800; letter-spacing: .05em; margin: 18px 0 10px; color: #eef3ee; }
.r-ability { font-size: 13.5px; line-height: 1.85; color: #a4b0aa; flex: 1; }
.r-metrics { display: flex; gap: 18px; margin-top: 14px; padding-top: 12px; border-top: 1px solid var(--ex-line); font-size: 11.5px; letter-spacing: .08em; color: #8a9892; flex-wrap: wrap; }
.r-metrics b { font-weight: 600; }
.rate-低 { color: #b2beb8; }
.rate-中 { color: var(--ex-gold); }
.rate-高 { color: #ffb347; }
.rate-极高 { color: #ff8a80; }
/* 禁忌：朱砂符纸封条质感 */
.r-taboo {
  position: relative; margin-top: 12px; padding: 9px 11px;
  border: 1px dashed rgba(214, 59, 50, .38); border-left: 2px solid rgba(214, 59, 50, .85);
  background: linear-gradient(90deg, rgba(142, 29, 26, .14), rgba(200, 176, 122, .04));
  color: #b6b0a2; font-size: 11.5px; line-height: 1.75;
}
.r-taboo span { display: block; margin-bottom: 3px; color: #e06a60; font-size: 10.5px; letter-spacing: .24em; }
.r-actions { display: flex; gap: 8px; margin-top: 16px; flex-wrap: wrap; }
.rl-btn {
  display: inline-flex; align-items: center; justify-content: center; padding: 8px 14px;
  font-family: var(--ex-serif); font-weight: 700; letter-spacing: .16em; font-size: 12px;
  border: 1px solid rgba(155, 243, 221, .3); cursor: pointer; background: transparent; color: var(--ex-paper); transition: .3s;
}
.rl-btn:hover { border-color: var(--ex-cyan-b); background: rgba(95, 191, 174, .08); }
.rl-btn-red { border-color: rgba(214, 59, 50, .5); color: #ff9a8f; }
.rl-btn-red:hover { border-color: var(--ex-red-b); background: rgba(142, 29, 26, .24); color: #fff; }

/* 机密文档弹层 */
.rl-overlay { position: fixed; inset: 0; z-index: 60; display: flex; align-items: center; justify-content: center; padding: 24px; background: rgba(0, 0, 0, .82); backdrop-filter: blur(4px); }
.rl-modal {
  position: relative; width: min(620px, 100%); max-height: 86vh; overflow-y: auto;
  background: #0a0e0f; border: 1px solid rgba(155, 243, 221, .24); border-left: 3px solid var(--ex-red-b);
  padding: 34px 36px 30px; color: var(--ex-paper); box-shadow: 0 40px 100px rgba(0, 0, 0, .95);
}
.rl-modal-close { position: absolute; top: 12px; right: 16px; border: 0; background: none; color: var(--ex-muted); font-size: 28px; line-height: 1; cursor: pointer; }
.rl-modal-close:hover { color: var(--ex-paper); }
.classified-mark { display: inline-block; float: right; font-size: 10px; letter-spacing: .2em; color: #ff9a8f; border: 1px solid rgba(214, 59, 50, .55); padding: 2px 8px; }
.fm-top { font-family: var(--ex-latin); font-size: 11px; letter-spacing: .42em; color: var(--ex-cyan); margin: 4px 0 12px; }
.rl-modal-title { font-family: var(--ex-brush); font-size: clamp(34px, 5vw, 52px); font-weight: 400; line-height: 1.1; letter-spacing: .06em; color: #eef3ee; margin-bottom: 24px; }
.rl-desc { display: grid; grid-template-columns: 96px 1fr; gap: 10px 14px; border-top: 1px solid var(--ex-line); border-bottom: 1px solid var(--ex-line); padding: 18px 0; font-size: 13px; }
.rl-desc dt { color: var(--ex-muted); letter-spacing: .16em; }
.rl-desc dd { color: #dfe5df; letter-spacing: .04em; }
.rl-content { margin: 20px 0 26px; padding: 16px 18px; border: 1px dashed rgba(214, 59, 50, .32); border-left: 2px solid rgba(214, 59, 50, .8); background: linear-gradient(90deg, rgba(142, 29, 26, .12), rgba(200, 176, 122, .04)); color: #c7c2b6; font-size: 14px; line-height: 2; letter-spacing: .04em; white-space: pre-wrap; }
.rl-modal-actions { display: flex; justify-content: flex-end; }

@media (max-width: 1080px) {
  .laws { grid-template-columns: 1fr; }
  .law { border-right: 0; border-bottom: 1px solid var(--ex-line); padding: 14px 0; }
  .law:not(:first-child) { padding-left: 0; }
  .law:last-child { border-bottom: 0; }
  .relic-grid { grid-template-columns: repeat(2, 1fr); }
  .acq-grid { grid-template-columns: repeat(3, 1fr); }
}
@media (max-width: 700px) {
  .stats { grid-template-columns: repeat(2, 1fr); }
  .stat:nth-child(2) { border-right: 0; }
  .stat:nth-child(-n+2) { border-bottom: 1px solid var(--ex-line); }
  .stat:nth-child(3) { padding-left: 0; }
  .portals { grid-template-columns: 1fr; }
  .relic-grid { grid-template-columns: 1fr; }
  .acq-grid { grid-template-columns: repeat(2, 1fr); }
  .giant-num { top: -18px; right: -8px; gap: 6px; font-size: 132px; }
  .giant-num .gn-seal { width: 30px; height: 30px; margin-top: 14px; }
}
</style>
