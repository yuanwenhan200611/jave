<template>
  <div class="explore-page">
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
      <SectNav active="explore" :username="username" @nav="k => emit('nav', k)" @logout="emit('logout')" />
    </div>

    <main class="ex-container ex-main">
      <!-- ================= HERO ================= -->
      <section class="ex-hero" id="top">
        <img class="ex-hero-bg" :src="heroBg" alt="" aria-hidden="true">
        <div class="ex-hero-shade" aria-hidden="true"></div>
        <div class="ex-hero-fog" aria-hidden="true"></div>
        <div class="hero-eyebrow-row">
          <div class="eyebrow">MYSTERY REVIVAL · GHOST DOMAIN ARCHIVE</div>
          <div class="hero-wallet">
            <span>诡币 <b>{{ data.coins }}</b></span>
            <span>侵蚀 <b :class="'er-' + erosionLevel">{{ data.erosion }}%</b></span>
          </div>
        </div>
        <h1>探索<span class="g">鬼域</span></h1>
        <div class="hero-en">EXPLORE THE GHOST DOMAINS</div>
        <p class="hero-lead">现实之下，另有鬼域。它们因鬼而生，依规则而存——扭曲距离，颠倒真假，隔绝一切。踏入之前，请先记住三条铁律。</p>
        <div class="laws">
          <div class="law" v-for="(l, i) in laws" :key="i">
            <b>IRON LAW · 0{{ i + 1 }}</b>
            <span>{{ l }}</span>
          </div>
        </div>

        <!-- 三分区入口 -->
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
              <span>风险 · <em>{{ z.risk }}</em></span>
              <span class="p-go">{{ activeZone === z.key ? '当前分区' : '进入 →' }}</span>
            </div>
          </button>
        </div>
      </section>

      <div v-if="error" class="ex-state">{{ error }}</div>
      <div v-else-if="loading" class="ex-state">正在接入鬼域坐标…</div>

      <template v-else>
        <!-- ================= 壹 · 可探索鬼域 ================= -->
        <section v-if="activeZone === 'explore'" key="explore" class="ex-sec s-explore">
          <div class="ex-sec-bg ex-explore-bg" aria-hidden="true"><img :src="exploreBg" alt=""></div>
          <div class="giant-num" aria-hidden="true">壹</div>
          <header class="sec-head">
            <div class="sec-kicker"><span class="cn">壹</span><span>SECTION 01 · EXPLORABLE</span></div>
            <h2 class="sec-title">可探索鬼域</h2>
            <div class="sec-en">EXPLORABLE GHOST DOMAINS · LOW RISK</div>
            <p class="sec-desc">
              游荡着大量低阶诡异。它们的杀人规则并不复杂，只要看破规律，就能找到破绽——<strong>破解杀人规则之后，便可以自身为契，尝试将它们收服</strong>。风险较低，适合初入此道者磨砺眼力。
            </p>
            <div class="chips">
              <span class="chip">低阶诡异密集</span><span class="chip">规则可破解</span><span class="chip">可契约收服</span><span class="chip">风险较低</span>
            </div>
          </header>

          <div class="stats">
            <div class="stat"><b>{{ pad(data.explore.length) }}</b><span>已登记鬼域</span></div>
            <div class="stat"><b>{{ pad(totalGhosts(data.explore)) }}</b><span>种诡异档案</span></div>
            <div class="stat"><b>{{ riskRange(data.explore) }}</b><span>危害等级区间</span></div>
            <div class="stat"><b>较低</b><span>综合风险评定</span></div>
          </div>
          <p class="stat-note">危害等级由低到高为 C 限制级、B 危险级、A 灾难级、S 毁灭级。等级只衡量危害程度，不代表厉鬼本身的恐怖程度。</p>

          <div class="domains">
            <article
              v-for="(r, i) in data.explore" :key="r.code"
              class="domain" :class="{ contracted: r.contracted }"
              tabindex="0" @click="openDetail(r)" @keyup.enter="openDetail(r)"
            >
              <span v-if="r.contracted" class="stamp">已收服</span>
              <div class="d-top">
                <span class="idx">GH-{{ pad(i + 1) }}</span>
                <span class="badge" :class="gradeCls(r.riskLevel)">{{ r.riskLevel }} 级 · {{ gradeLabel(r.riskLevel) }}</span>
              </div>
              <h3>「{{ r.name }}」</h3>
              <div class="alias">别名 · {{ r.alias || '无名' }}　｜　{{ r.category || r.location }}</div>
              <p class="d-desc">{{ r.intro }}</p>
              <div class="d-loc">坐标 · {{ r.location }}</div>
              <div class="d-meta">
                <span>游荡诡异 · {{ ghostTypes(r) }} 类</span>
                <span class="d-status" :class="stateCls(r)">{{ stateText(r, 'explore') }}</span>
              </div>
              <div class="d-foot">
                <span>风险 · {{ exploreRiskWord(r.riskLevel) }}</span>
                <span class="go">查看档案 <i>→</i></span>
              </div>
            </article>
          </div>
        </section>

        <!-- ================= 贰 · 鬼当铺 ================= -->
        <section v-else-if="activeZone === 'pawn'" key="pawn" class="ex-sec s-pawn">
          <div class="ex-sec-bg ex-pawn-bg" aria-hidden="true"><img :src="pawnBg" alt=""></div>
          <div class="giant-num green" aria-hidden="true">贰</div>
          <header class="sec-head">
            <div class="sec-kicker"><span class="cn">贰</span><span>SECTION 02 · NEUTRAL GROUND</span></div>
            <h2 class="sec-title brush">鬼当铺</h2>
            <div class="sec-en">THE GHOST PAWNBROKER · NEUTRAL GROUND</div>
            <p class="sec-desc">没有来路，也没有去路。这里只做交易，不问善恶。</p>
            <div class="chips">
              <span class="chip">中立特殊鬼域</span><span class="chip">支持交易</span><span class="chip">价值对等</span><span class="chip">不存在善意</span>
            </div>
          </header>

          <div class="pawn-lore">
            <div class="lore-left">
              <p class="lore-lead">在《神秘复苏》的世界里，鬼当铺是一处<em>中立</em>的灵异之地。它不追杀你，也不放过你。</p>
              <p class="lore-p">你可以向柜台提出想要的——一条<strong>线索</strong>、一次<strong>契机</strong>，或是一件<strong>灵异物品</strong>。作为交换，你必须完成它给出的任务。所求之物越贵重，任务就越接近必死。</p>
              <p class="lore-p">当铺不讨价还价，也不网开一面。它给出的价码永远公道——公道到让你清楚地知道，自己拿什么在换。</p>
              <div class="lore-warn">记住：诡异无法消灭。交易只有生死博弈，不存在善意。</div>
            </div>
            <div class="pawn-rules">
              <div class="pr-item" v-for="p in principles" :key="p.no">
                <span class="pr-no">{{ p.no }}</span>
                <div>
                  <h4>{{ p.title }}</h4>
                  <p>{{ p.desc }}</p>
                </div>
              </div>
            </div>
          </div>

          <!-- 柜台 -->
          <div class="counter">
            <div class="counter-head">
              <div class="counter-title"><span class="lantern-dot"></span>柜台</div>
              <div class="counter-status">THE COUNTER IS AWAKE <b>营业中</b><span class="cs-coins">｜ 你的诡币 {{ data.coins }}</span></div>
            </div>

            <div class="counter-body">
              <!-- 壹 提出所求 -->
              <div class="c-col left">
                <div class="c-step"><i>壹</i>提出所求</div>
                <div class="ptabs">
                  <button
                    v-for="t in wishTabs" :key="t.key" type="button"
                    class="ptab" :class="{ active: wishTab === t.key }" @click="wishTab = t.key"
                  >
                    <b>{{ t.key }}</b><span>{{ t.sub }}</span>
                  </button>
                </div>
                <div class="opts">
                  <button
                    v-for="w in tabWishes" :key="w.code" type="button"
                    class="opt" :class="{ selected: selectedWish && selectedWish.code === w.code }"
                    @click="selectWish(w)"
                  >
                    <div class="opt-top">
                      <span class="opt-title">{{ w.icon }} {{ w.name }}</span>
                      <span class="vtag" :class="valueCls(w.valueLevel)">{{ w.valueLevel }}</span>
                    </div>
                    <div class="opt-desc">{{ w.description }}</div>
                    <div class="opt-task">对价任务 · <b>{{ w.taskTitle }}</b>（{{ w.taskRisk }} 等）· 定金 {{ w.coinCost }} 诡币</div>
                    <span v-if="pendingWish(w.code)" class="opt-signed">已立契约 · 待履约</span>
                  </button>
                  <p v-if="!tabWishes.length" class="opt-empty">这一类所求，柜台暂时没有回应。</p>
                </div>
                <p class="c-foot-note">所求越贵重，柜台给出的任务就越接近必死。选好之后，看右侧的回函。</p>
              </div>

              <!-- 贰 柜台回函 -->
              <div class="c-col right">
                <div class="c-step"><i>贰</i>柜台回函</div>

                <div v-if="!selectedWish" class="paper paper-blank">
                  <div class="paper-empty">
                    <span class="pe-big">契</span>
                    <span>柜台后没有声音。<br>挑一样你想换走的东西，柜台才会落笔。</span>
                  </div>
                </div>

                <div v-else class="paper-wrap">
                  <div class="paper">
                    <div class="paper-head">
                      <div class="paper-en">THE GHOST PAWNBROKER · CONTRACT</div>
                      <div class="paper-title">典当契</div>
                      <div class="paper-no">NO.{{ contractNo }} · 鬼当铺柜台出具</div>
                    </div>
                    <dl class="paper-rows">
                      <div class="prow"><dt>立契人</dt><dd>{{ username }}（无名散人）</dd></div>
                      <div class="prow"><dt>所求之物</dt><dd><strong>{{ selectedWish.name }}</strong><span class="pd">{{ selectedWish.description }}</span></dd></div>
                      <div class="prow"><dt>当铺估值</dt><dd><strong>{{ selectedWish.valueLevel }}</strong><span class="pd">价值越高，对价越重。</span></dd></div>
                      <div class="prow task"><dt>对价任务</dt><dd><strong>{{ selectedWish.taskTitle }}</strong><span class="pd">{{ selectedWish.taskDesc }}</span></dd></div>
                      <div class="prow">
                        <dt>对等难度</dt>
                        <dd>
                          <span class="diff-bars"><i v-for="n in 5" :key="n" :class="{ on: n <= riskBars(selectedWish.taskRisk) }"></i></span>{{ stemLabel(selectedWish.taskRisk) }} · {{ gradeLabel(selectedWish.taskRisk) }}
                        </dd>
                      </div>
                      <div class="prow"><dt>交易定金</dt><dd>{{ selectedWish.coinCost }} 诡币<span class="pd">立契即扣，违约不退。</span></dd></div>
                      <div class="prow"><dt>完成代价</dt><dd>侵蚀 +{{ selectedWish.erosionCost }}%</dd></div>
                      <div class="prow breach"><dt>违约责任</dt><dd>侵蚀 +{{ selectedWish.defaultErosion }}% · 定金不退，不足者以魂补足。</dd></div>
                      <div class="prow"><dt>交易所得</dt><dd>{{ selectedWish.reward }}</dd></div>
                      <div class="prow"><dt>真实效用</dt><dd><span class="pd">{{ selectedWish.effectDesc }}</span></dd></div>
                    </dl>
                    <div class="paper-foot">
                      <div class="fine">诡异无法消灭。<br>本契只论对价，不含善意。签字即视为自愿以命抵账。</div>
                      <div class="seal-tier">{{ stemLabel(selectedWish.taskRisk) }}</div>
                    </div>
                  </div>
                  <div class="paper-actions">
                    <button type="button" class="btn-sign" :disabled="busyId === 'request'" @click="doRequest">
                      {{ busyId === 'request' ? '落笔中…' : '签字画押 · 立契' }}
                    </button>
                    <button type="button" class="btn-reset" @click="selectedWish = null">清空重选</button>
                  </div>
                </div>
              </div>
            </div>

            <!-- 已立契约 / 账簿 -->
            <div class="signed-wrap">
              <div class="signed-h">已立契约 · 生死自负 <span>{{ data.trades?.length || 0 }} 笔</span></div>
              <p v-if="!data.trades?.length" class="signed-empty">账簿上还没有你的名字。</p>
              <div v-else class="signed-list">
                <div v-for="t in data.trades" :key="t.id" class="signed-row">
                  <div class="sr-main">
                    <b>{{ t.icon }}</b>
                    <span class="sr-name">{{ t.wishName }}</span>
                    <span class="sr-task">对价任务「{{ t.taskTitle }}」· 难度 {{ t.taskRisk }} 等 · 定金 {{ t.coinCost }} 诡币</span>
                  </div>
                  <span class="sr-state" :class="'sr-' + t.status">{{ t.status }}</span>
                  <div class="sr-actions" v-if="t.status === '待履约'">
                    <button type="button" class="sr-btn ok" :disabled="busyId === 't' + t.id" @click="settle(t, true)">
                      {{ busyId === 't' + t.id ? '结算中…' : '完成履约' }}
                    </button>
                    <button type="button" class="sr-btn bad" :disabled="busyId === 't' + t.id" @click="settle(t, false)">违约</button>
                  </div>
                  <span v-else class="sr-done">侵蚀 +{{ t.status === '已完成' ? t.erosionCost : t.defaultErosion }}%</span>
                </div>
              </div>
            </div>
          </div>
        </section>

        <!-- ================= 叁 · 禁忌高危鬼域 ================= -->
        <section v-else key="taboo" class="ex-sec s-taboo">
          <div class="ex-sec-bg ex-taboo-bg" aria-hidden="true"><img :src="tabooBg" alt=""></div>
          <div class="giant-num red" aria-hidden="true">叁</div>
          <header class="sec-head">
            <div class="sec-kicker"><span class="cn">叁</span><span>SECTION 03 · FORBIDDEN</span></div>
            <h2 class="sec-title">禁忌高危鬼域</h2>
            <div class="sec-en">FORBIDDEN GHOST DOMAINS · DO NOT ENTER</div>
            <p class="sec-desc">
              以下区域<strong>不建议进入</strong>。风险极高，生还率极低——但每一处，都藏着足以让驭鬼者铤而走险的高额回报。若你没有非去不可的理由，请把这一页翻过去。
            </p>
            <div class="chips">
              <span class="chip hot">不建议进入</span><span class="chip">风险极高</span><span class="chip">高额回报</span><span class="chip">S · A 级</span>
            </div>
          </header>

          <div class="warn-strip">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" aria-hidden="true">
              <path d="M12 3 22 20H2Z" /><path d="M12 9v5M12 17v.5" />
            </svg>
            <b>高危警示 · 不建议进入</b>
            <span>风险极高，回报同样极高。进入之前，先想清楚你还有什么放不下。</span>
          </div>

          <div class="forbids">
            <article v-for="(r, i) in data.taboo" :key="r.code" class="forbid" @click="openDetail(r)">
              <div class="forbid-left">
                <div class="forbid-code">FORBIDDEN-{{ pad(i + 1) }}</div>
                <div class="forbid-name">{{ ghostShort(r.name) }}</div>
                <div class="forbid-rating">{{ r.riskLevel }} 级 · {{ gradeLabel(r.riskLevel) }}</div>
                <div class="forbid-event">{{ eventPrefix(r.name) }}</div>
                <div class="forbid-alias"><span>别名 · {{ r.alias || '无名' }}</span><span>{{ r.category }}</span></div>
              </div>
              <div class="forbid-mid">
                <p class="forbid-desc">{{ r.intro }}</p>
                <div class="rewards">
                  <div class="rewards-h">高额回报 · REWARDS</div>
                  <div class="reward" v-for="(x, xi) in tabooRewards(r)" :key="xi">{{ x }}</div>
                </div>
              </div>
              <div class="forbid-right">
                <div class="surv">
                  <b>{{ r.survivalRate || '—' }}</b>
                  <span>已登记生还率</span>
                </div>
                <div class="danger">
                  <div class="dlabel">危险度 {{ r.danger || 0 }}/100</div>
                  <div class="danger-bars">
                    <i v-for="n in 10" :key="n" :class="{ on: n <= Math.round((r.danger || 0) / 10) }"></i>
                  </div>
                </div>
                <button
                  type="button" class="btn-forbid" :disabled="busyId === r.code"
                  @click.stop="askEnterTaboo(r)"
                >{{ busyId === r.code ? '进入中…' : (r.attempted ? '继续探索' : '强行进入') }}</button>
                <div class="forbid-state" :class="stateCls(r)">{{ stateText(r, 'taboo') }}</div>
              </div>
            </article>
          </div>

          <div class="s03-outro">
            <p>禁忌不是挑战，是告诫。若你执意前往——<em>生死自负</em>。</p>
            <div class="seal-feng">封</div>
          </div>
        </section>
      </template>
    </main>

    <!-- ================= 鬼域档案弹层 ================= -->
    <div v-if="detail" class="ex-mask" @click.self="detail = null">
      <div class="ex-modal dm">
        <button type="button" class="ex-x" @click="detail = null">×</button>
        <div class="dm-top">
          <span>{{ detail.zone === 'taboo' ? 'FORBIDDEN' : 'ARCHIVE' }} · {{ detail.code }}</span>
          <span class="lv" :class="gradeCls(detail.riskLevel)">{{ detail.riskLevel }} 级 · {{ gradeLabel(detail.riskLevel) }}</span>
          <span class="dm-state" :class="stateCls(detail)">{{ stateText(detail, detail.zone) }}</span>
        </div>
        <div class="dm-title">「{{ detail.name }}」</div>
        <div class="dm-alias">别名 · {{ detail.alias || '无名' }}　｜　{{ detail.category }}　｜　{{ detail.location }}</div>
        <div class="dm-desc">{{ detail.intro }}</div>
        <div class="dm-sec-h">游荡诡异</div>
        <div class="ghost">
          <div class="ghost-head">
            <span class="ghost-name">{{ detail.icon }} {{ detail.ghostDesc }}</span>
            <span class="ghost-tier">{{ detail.ghostCount }}</span>
          </div>
          <dl class="rule-list">
            <div class="rule-item"><dt>杀人规则</dt><dd>{{ detail.ruleHint }}</dd></div>
            <div class="rule-item"><dt>契约收服</dt><dd>{{ detail.contractHint }}</dd></div>
            <div class="rule-item"><dt>可能回报</dt><dd>{{ detail.rewardDesc }}</dd></div>
            <div class="rule-item" v-if="detail.survivalRate">
              <dt>生还率</dt><dd>{{ detail.survivalRate }} · 危险度 {{ detail.danger || 0 }}/100</dd>
            </div>
          </dl>
        </div>
        <div class="dm-actions">
          <button type="button" class="btn btn-red" :disabled="busyId === detail.code" @click="enterFromDetail(detail)">
            {{ busyId === detail.code ? '进入中…' : (detail.zone === 'taboo' ? '强行进入' : (detail.attempted ? '继续探索' : '进入探索')) }} →
          </button>
          <button type="button" class="btn btn-ghost" @click="detail = null">合上档案</button>
          <span class="dm-hint">规则破译后方可契约收服；失败者将被留在鬼域。</span>
        </div>
      </div>
    </div>

    <!-- ================= 禁忌进入确认弹层 ================= -->
    <div v-if="tabooTarget" class="ex-mask" @click.self="tabooTarget = null">
      <div class="ex-modal modal-forbid">
        <button type="button" class="ex-x" @click="tabooTarget = null">×</button>
        <div class="fm-top">WARNING · FORBIDDEN AREA</div>
        <div class="fm-title">{{ ghostShort(tabooTarget.name) }}</div>
        <div class="fm-meta">
          <span>{{ tabooTarget.riskLevel }} 级 · {{ gradeLabel(tabooTarget.riskLevel) }}</span>
          <span>生还率 {{ tabooTarget.survivalRate || '极低' }}</span>
          <span>危险度 {{ tabooTarget.danger || 0 }}/100</span>
        </div>
        <p class="fm-desc">{{ tabooTarget.intro }}</p>
        <div class="fm-box">
          <div class="fm-row"><span>杀人规则</span><p>{{ tabooTarget.ruleHint }}</p></div>
          <div class="fm-row">
            <span>高额回报</span>
            <ul><li v-for="(x, xi) in tabooRewards(tabooTarget)" :key="xi">{{ x }}</li></ul>
          </div>
          <div class="fm-row">
            <span>警告</span>
            <p>这里游荡着高危本源诡异，失败将被永远留在里面。诡异无法被消灭，只遵循自身规则。请确认你已备好意识锚点与退路。</p>
          </div>
        </div>
        <div class="fm-actions">
          <button type="button" class="btn btn-ghost" @click="tabooTarget = null">退回去</button>
          <button type="button" class="btn-hold" :disabled="busyId === tabooTarget.code" @click="confirmTaboo">
            {{ busyId === tabooTarget.code ? '进入中…' : '仍然进入' }}
          </button>
        </div>
        <p class="fm-hint">消耗意识锚点可在鬼域内回溯一次 · 沦陷后侵蚀将大幅上升</p>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed, inject, nextTick, onMounted, onUnmounted, ref } from 'vue'
import SectNav from './SectNav.vue'
import { useToast } from '../composables/useToast'
import {
  gxRealms, gxPawnRequest, gxPawnSettle,
  gxAcceptCommission, gxDomainEnter
} from '../api/gx'
import heroBg from '../assets/ex-hero-bg.jpg'
import exploreBg from '../assets/ex-explore-bg.jpg'
import pawnBg from '../assets/ex-pawn-hero.jpg'
import tabooBg from '../assets/ex-taboo-bg.jpg'

const props = defineProps({ username: { type: String, required: true } })
const emit = defineEmits(['nav', 'logout'])
const { showToast } = useToast()
const enterDomain = inject('enterDomain', () => {})

/* ---------- 静态叙事文案 ---------- */
const laws = ['鬼无法被杀死。', '能对付鬼的只有鬼。', '洞察鬼的规律。']
const zones = [
  { key: 'explore', no: '01', en: 'LOW RISK', cn: '壹', acc: 'grey', label: '可探索鬼域', desc: '游荡着大量低阶诡异。破解杀人规则，即可尝试契约收服。', risk: '较低' },
  { key: 'pawn', no: '02', en: 'NEUTRAL', cn: '贰', acc: 'green', label: '鬼当铺', desc: '中立的特殊鬼域。只做交易：提出所求，完成对等的任务。', risk: '对等' },
  { key: 'taboo', no: '03', en: 'FORBIDDEN', cn: '叁', acc: 'red', label: '禁忌高危鬼域', desc: '不建议进入。风险极高——但每一处，都藏着高额回报。', risk: '极高' }
]
const principles = [
  { no: '01', title: '只换不救', desc: '当铺不做善事，也不做恶事。它只做交易——你带来什么，决定你能带走什么。' },
  { no: '02', title: '价码对等', desc: '所求的线索、契机、灵异物品越贵重，它给出的任务难度就越与之对等，直至十死无生。' },
  { no: '03', title: '立契无悔', desc: '契约一旦落笔，期限之内必须完成。逾期者，以命抵账，不足者以魂补足。' },
  { no: '04', title: '无关善恶', desc: '诡异无法消灭。不要向柜台祈求怜悯——这里只有对价，没有善意。' }
]
const wishTabs = [
  { key: '线索', sub: '你想知道的' },
  { key: '契机', sub: '你想得到的' },
  { key: '灵异物品', sub: '你想握在手里的' }
]

/* ---------- 状态 ---------- */
const activeZone = ref('explore')
const data = ref({ explore: [], pawn: [], taboo: [], wishes: [], trades: [], ongoingCommissionIds: [], coins: 0, erosion: 0 })
const loading = ref(true)
const error = ref('')
const busyId = ref(null)
const detail = ref(null)
const tabooTarget = ref(null)
const selectedWish = ref(null)
const wishTab = ref('线索')
const progress = ref(0)

/* 飘灰粒子 */
const ash = Array.from({ length: 16 }, (_, i) => ({
  left: (i * 37 + 8) % 100,
  size: 2 + ((i * 5) % 3),
  dur: 12 + ((i * 7) % 12),
  delay: -((i * 3) % 18),
  dx: ((i % 5) - 2) * 26
}))

const erosionLevel = computed(() => (data.value.erosion || 0) >= 70 ? 'high' : (data.value.erosion || 0) >= 45 ? 'mid' : 'low')

/* ---------- 鬼当铺 ---------- */
const tabWishes = computed(() => (data.value.wishes || []).filter(w => w.category === wishTab.value))
const contractNo = computed(() => {
  const w = selectedWish.value
  if (!w) return '0000'
  const list = data.value.wishes || []
  const idx = Math.max(0, list.findIndex(x => x.code === w.code))
  return String(317 + idx * 26).padStart(4, '0')
})
function pendingWish(code) { return (data.value.trades || []).some(t => t.status === '待履约' && t.wishCode === code) }
function valueCls(v) { return ({ '低': 'v-1', '中': 'v-2', '高': 'v-3', '极高': 'v-4' })[v] || 'v-1' }
function riskBars(lv) { return ({ D: 1, C: 2, B: 3, A: 4, 'A+': 4, S: 5 })[lv] || 2 }
function stemLabel(lv) { return ({ D: '丁等', C: '丙等', B: '乙等', A: '甲等', 'A+': '甲等', S: '绝等' })[lv] || '丁等' }

/* ---------- 展示辅助 ---------- */
const GRADE = { S: '毁灭级', A: '灾难级', 'A+': '灾难级', B: '危险级', C: '限制级', D: '轻微级', '特': '等价交易' }
const RISK_ORDER = ['D', 'C', 'B', 'A', 'A+', 'S']
function gradeLabel(lv) { return GRADE[lv] || '未知级' }
function gradeCls(lv) { return ({ D: 'd', C: 'c', B: 'b', A: 'a', 'A+': 'a', S: 's', '特': 't' })[lv] || 'c' }
function pad(n) { return String(n == null ? 0 : n).padStart(2, '0') }
function totalGhosts(list) {
  let sum = 0
  for (const r of (list || [])) {
    const m = String(r.ghostCount || '').match(/[×xX*]\s*(\d+)/)
    sum += m ? parseInt(m[1], 10) : 1
  }
  return sum
}
function ghostTypes(r) {
  const m = String(r.ghostCount || '').match(/[×xX*]\s*(\d+)/)
  return m ? parseInt(m[1], 10) : 1
}
function riskRange(list) {
  const arr = (list || []).map(r => r.riskLevel).filter(l => RISK_ORDER.includes(l))
  if (!arr.length) return '—'
  arr.sort((a, b) => RISK_ORDER.indexOf(a) - RISK_ORDER.indexOf(b))
  const lo = arr[0], hi = arr[arr.length - 1]
  return lo === hi ? lo : lo + '—' + hi
}
function splitRewards(s) { return String(s || '').split('|').map(x => x.trim()).filter(Boolean) }
function tabooRewards(r) {
  const list = splitRewards(r.rewards)
  return list.length ? list : [r.rewardDesc].filter(Boolean)
}
function exploreRiskWord(lv) { return ({ D: '极低', C: '较低', B: '较低', A: '较高', 'A+': '高', S: '极高' })[lv] || '较低' }
/** 从「第七高中事件【敲门鬼】」里取出「敲门鬼」 */
function ghostShort(name) {
  const m = String(name || '').match(/【(.+?)】/)
  return m ? m[1] : String(name || '')
}
/** 从「第七高中事件【敲门鬼】」里取出「第七高中事件」 */
function eventPrefix(name) {
  const s = String(name || '')
  const i = s.indexOf('【')
  return i > 0 ? s.slice(0, i) : s
}
function stateText(r, zone) {
  if (r.contracted) return '已契约收服'
  if (r.cleared) return zone === 'taboo' ? '已攻克' : '已破解'
  if (r.attempted) return '探索中'
  return zone === 'taboo' ? '高危未入' : '可探索'
}
function stateCls(r) {
  if (r.contracted) return 'st-contracted'
  if (r.cleared) return 'st-cleared'
  if (r.attempted) return 'st-attempted'
  return r.zone === 'taboo' ? 'st-danger' : 'st-new'
}

/* ---------- 滚动进度 ---------- */
function onScroll() {
  const doc = document.documentElement
  const max = doc.scrollHeight - doc.clientHeight
  progress.value = max > 0 ? Math.min(1, Math.max(0, window.scrollY / max)) : 0
}

/* ---------- 数据加载 ---------- */
async function load() {
  loading.value = true
  error.value = ''
  try {
    data.value = await gxRealms(props.username)
    if (selectedWish.value) {
      const still = (data.value.wishes || []).find(w => w.code === selectedWish.value.code)
      selectedWish.value = still || null
    }
    if (!selectedWish.value && data.value.wishes && data.value.wishes.length) {
      const has = data.value.wishes.some(w => w.category === wishTab.value)
      if (!has) wishTab.value = data.value.wishes[0].category
    }
  } catch (e) {
    error.value = e.message
  } finally {
    loading.value = false
  }
}

/* ---------- 分区切换 ---------- */
function goZone(key) {
  activeZone.value = key
  nextTick(() => {
    const el = document.querySelector('.ex-sec')
    if (el) {
      const y = el.getBoundingClientRect().top + window.scrollY - 16
      window.scrollTo({ top: y, behavior: 'smooth' })
    }
  })
}

/* ---------- 档案与进入鬼域 ---------- */
function openDetail(r) { detail.value = r }

async function doEnter(r) {
  busyId.value = r.code
  try {
    if (r.commissionId && !(data.value.ongoingCommissionIds || []).includes(r.commissionId)) {
      await gxAcceptCommission(props.username, r.commissionId)
    }
    if (!r.commissionId) { showToast('该鬼域暂未开放探索'); return }
    const res = await gxDomainEnter(props.username, r.commissionId)
    const id = res.instance && res.instance.id
    showToast('已进入「' + r.name + '」，谨慎探索')
    if (id) enterDomain(id)
    else await load()
  } catch (e) {
    showToast(e.message)
  } finally {
    busyId.value = null
  }
}
function enterRealm(r) { doEnter(r) }
function askEnterTaboo(r) { tabooTarget.value = r }
function confirmTaboo() {
  const r = tabooTarget.value
  tabooTarget.value = null
  doEnter(r)
}
function enterFromDetail(r) {
  detail.value = null
  if (r.zone === 'taboo') askEnterTaboo(r)
  else enterRealm(r)
}

/* ---------- 鬼当铺 ---------- */
function selectWish(w) { selectedWish.value = w }
async function doRequest() {
  if (busyId.value) return
  const w = selectedWish.value
  if (!w) { showToast('先选一样想换走的东西'); return }
  busyId.value = 'request'
  try {
    await gxPawnRequest(props.username, w.code)
    showToast('已立契约：接下任务「' + w.taskTitle + '」，定金 ' + w.coinCost + ' 诡币已扣')
    selectedWish.value = null
    await load()
  } catch (e) {
    showToast(e.message)
  } finally {
    busyId.value = null
  }
}
async function settle(t, complete) {
  busyId.value = 't' + t.id
  try {
    const res = await gxPawnSettle(props.username, t.id, complete)
    showToast(complete
      ? '履约完成 · 取得所求 · ' + res.detail
      : '违约反噬 · 侵蚀 +' + res.erosionDelta + '%')
    await load()
  } catch (e) {
    showToast(e.message)
  } finally {
    busyId.value = null
  }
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
   参考页风格：黑底 / 宣纸色衬线字 / 暗红主色 / 荧光绿当铺 / 警示红禁忌
   ============================================================ */
.explore-page {
  --ex-bg: #050505;
  --ex-paper: #e9e4d8;
  --ex-dim: #b9b3a5;
  --ex-muted: #7d786e;
  --ex-red: #a8171b;
  --ex-red-b: #ff4136;
  --ex-line: rgba(233, 228, 216, .14);
  --ex-green: #72ffb6;
  --ex-gold: #d6b06a;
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
.explore-page ::selection { background: var(--ex-red); color: #fff; }
/* 100vw 含纵向滚动条宽度（约 15px），会带来 8px 横向可滚动余量 —— 仅在探索页挂载时裁掉 */
:global(html:has(.explore-page)), :global(body:has(.explore-page)) { overflow-x: hidden; }
.ex-container { width: min(1240px, calc(100% - 48px)); margin: 0 auto; position: relative; z-index: 2; }
.ex-topnav { padding-top: 14px; position: relative; z-index: 20; }
.ex-topnav :deep(.navbar) { border-bottom-color: var(--ex-line); }
.ex-topnav :deep(.nav-title) { color: var(--ex-paper); }
.ex-topnav :deep(.nav-links li.active) { color: var(--ex-paper); }
.ex-topnav :deep(.nav-links li.active::after) { background: var(--ex-red-b); }
.ex-main { padding-bottom: 40px; }

/* ---------- 全局质感 ---------- */
.ex-progress {
  position: fixed; top: 0; left: 0; right: 0; height: 2px; z-index: 46;
  background: linear-gradient(90deg, var(--ex-red), var(--ex-red-b));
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
  background: rgba(232, 228, 218, .6); filter: blur(.4px);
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
    radial-gradient(58% 56% at 22% 20%, rgba(168, 23, 27, .17), transparent 70%),
    radial-gradient(46% 42% at 82% 30%, rgba(233, 228, 216, .06), transparent 70%),
    linear-gradient(180deg, #080808 0%, #050505 100%);
}
/* HERO 背景图（浓雾中的苍白骷髅） */
.ex-hero-bg {
  position: absolute; inset: 0; width: 100%; height: 100%; object-fit: cover;
  object-position: center 38%; z-index: -1; pointer-events: none;
  filter: brightness(.92) contrast(1.1); transform: scale(1.05);
  animation: exHeroZoom 28s ease-in-out infinite alternate;
}
@keyframes exHeroZoom { to { transform: scale(1.13) translateY(-1.4%); } }
.ex-hero-shade {
  position: absolute; inset: 0; z-index: -1; pointer-events: none;
  background:
    linear-gradient(90deg, rgba(5, 5, 5, .9) 0%, rgba(5, 5, 5, .62) 30%, rgba(5, 5, 5, .08) 62%, rgba(5, 5, 5, .4) 100%),
    linear-gradient(180deg, rgba(5, 5, 5, .8) 0%, rgba(5, 5, 5, .1) 22%, rgba(5, 5, 5, .12) 50%, rgba(5, 5, 5, .95) 90%, #050505 100%);
}
.ex-hero-fog {
  position: absolute; inset: 0; z-index: -1; pointer-events: none; filter: blur(12px);
  background:
    radial-gradient(60% 38% at 20% 80%, rgba(210, 210, 210, .11), transparent 70%),
    radial-gradient(50% 34% at 80% 90%, rgba(190, 190, 190, .08), transparent 70%);
  animation: exFogMove 18s ease-in-out infinite alternate;
}
@keyframes exFogMove { to { transform: translateX(4%) translateY(-2%) scale(1.06); } }
.hero-eyebrow-row { display: flex; align-items: center; justify-content: space-between; gap: 16px; flex-wrap: wrap; }
.eyebrow { display: flex; align-items: center; gap: 14px; font-family: var(--ex-latin); font-size: 11.5px; letter-spacing: .4em; color: #c2bdb1; }
.eyebrow::before { content: ""; width: 44px; height: 1px; background: var(--ex-red-b); flex-shrink: 0; }
.hero-wallet { display: flex; align-items: center; gap: 18px; font-size: 12px; letter-spacing: .16em; color: var(--ex-muted); }
.hero-wallet b { color: var(--ex-paper); font-weight: 600; margin-left: 6px; font-size: 13px; }
.hero-wallet b.er-high { color: #ff5a4f; }
.hero-wallet b.er-mid { color: #ffb347; }
.ex-hero h1 {
  font-size: clamp(62px, 11vw, 148px); font-weight: 900; line-height: 1.02; letter-spacing: .04em;
  margin: 22px 0 6px; color: #f2eee4; text-shadow: 0 6px 60px rgba(0, 0, 0, .88);
}
.ex-hero h1 .g { color: var(--ex-red-b); display: inline-block; text-shadow: 0 0 46px rgba(255, 40, 30, .38); animation: glitchFlicker 9s infinite; }
@keyframes glitchFlicker {
  0%, 91%, 100% { opacity: 1; transform: none; }
  92% { opacity: .5; transform: translate(-3px, 1px) skewX(-5deg); }
  93% { opacity: 1; transform: translate(2px, -1px); }
  94% { opacity: .28; }
  95% { opacity: 1; transform: none; }
}
.hero-en { font-family: var(--ex-latin); letter-spacing: .54em; font-size: clamp(11px, 1.3vw, 15px); color: #d0cbc0; margin: 4px 0 26px; }
.hero-lead { max-width: 580px; font-size: 16px; line-height: 2.05; color: #c7c2b6; }
.laws {
  display: flex; margin: 30px 0 36px; border-top: 1px solid var(--ex-line); border-bottom: 1px solid var(--ex-line);
  width: fit-content; max-width: 100%; flex-wrap: wrap;
}
.law { padding: 13px 28px; border-right: 1px solid var(--ex-line); }
.law:first-child { padding-left: 0; }
.law:last-child { border-right: 0; }
.law b { display: block; font-family: var(--ex-latin); font-size: 9.5px; letter-spacing: .3em; color: var(--ex-red-b); font-weight: 600; margin-bottom: 4px; }
.law span { font-size: 16px; letter-spacing: .08em; font-weight: 600; white-space: nowrap; color: var(--ex-paper); }

/* 三分区入口 */
.portals { display: grid; grid-template-columns: repeat(3, 1fr); gap: 16px; }
.portal {
  position: relative; display: block; width: 100%; text-align: left; cursor: pointer; font-family: inherit; color: inherit;
  padding: 22px 24px 18px; border: 1px solid rgba(233, 228, 216, .18); background: rgba(8, 8, 8, .58);
  backdrop-filter: blur(8px); -webkit-backdrop-filter: blur(8px); overflow: hidden;
  transition: transform .4s, border-color .4s, background .4s;
}
.portal::before { content: ""; position: absolute; left: 0; top: 0; bottom: 0; width: 2px; background: var(--acc, #ccc); opacity: .75; }
.portal::after {
  content: ""; position: absolute; inset: 0; pointer-events: none;
  background: linear-gradient(120deg, transparent 30%, rgba(255, 255, 255, .05) 50%, transparent 70%);
  transform: translateX(-110%); transition: transform .8s;
}
.portal:hover { transform: translateY(-5px); border-color: rgba(233, 228, 216, .45); background: rgba(14, 14, 14, .76); }
.portal:hover::after { transform: translateX(110%); }
.portal.on { border-color: rgba(233, 228, 216, .42); background: rgba(14, 14, 14, .8); box-shadow: 0 24px 60px -30px rgba(0, 0, 0, .95); }
.portal[data-acc="grey"] { --acc: #e2ded2; }
.portal[data-acc="green"] { --acc: #72ffb6; }
.portal[data-acc="red"] { --acc: #ff5a4f; }
.p-top { display: flex; justify-content: space-between; align-items: center; font-family: var(--ex-latin); font-size: 11px; letter-spacing: .3em; color: var(--ex-muted); }
.p-cn { font-family: var(--ex-serif); font-size: 12px; letter-spacing: .2em; color: var(--acc); font-weight: 700; }
.portal h3 { font-size: 26px; font-weight: 800; letter-spacing: .1em; margin: 10px 0 8px; color: #f1ede3; }
.portal p { font-size: 13.5px; color: #a9a498; line-height: 1.85; min-height: 50px; }
.p-foot {
  margin-top: 14px; padding-top: 12px; border-top: 1px dashed rgba(255, 255, 255, .12);
  display: flex; justify-content: space-between; gap: 10px; font-size: 12px; letter-spacing: .15em; color: #9a958a;
}
.p-foot em { font-style: normal; color: var(--acc); }
.p-go { color: var(--ex-paper); }
.portal.on .p-go { color: var(--acc); }

.ex-state { padding: 110px 0 130px; text-align: center; color: var(--ex-muted); letter-spacing: .24em; font-size: 14px; }

/* ============================================================
   分区通用
   ============================================================ */
.ex-sec {
  position: relative; isolation: isolate; padding: 88px 0 100px;
  --acc: #d9d5c9;
  animation: secIn .65s cubic-bezier(.2, .7, .2, 1) both;
}
@keyframes secIn { from { opacity: 0; transform: translateY(24px); } to { opacity: 1; transform: none; } }
.ex-sec::before {
  content: ""; position: absolute; top: 0; bottom: 0; left: 50%; width: 100vw; transform: translateX(-50%);
  z-index: -2; pointer-events: none; background: var(--sec-bg, #050505);
}
.s-explore { --acc: #d9d5c9; --sec-bg: #050505; }
.s-pawn { --acc: #72ffb6; --sec-bg: #050807; }
.s-taboo { --acc: #ff4136; --sec-bg: #060303; }

/* 分区背景图通用层 */
.ex-sec-bg {
  position: absolute; top: 0; bottom: 0; left: 50%; width: 100vw;
  transform: translateX(-50%); z-index: -2; pointer-events: none; overflow: hidden;
}
.ex-sec-bg img { width: 100%; height: 100%; object-fit: cover; display: block; }
.ex-sec-bg::after { content: ""; position: absolute; inset: 0; pointer-events: none; }
/* 壹 · 可探索鬼域：昏暗楼道（灰度 + 顶部渐隐） */
.ex-explore-bg { height: 860px; bottom: auto; }
.ex-explore-bg img { object-position: center 42%; opacity: .36; filter: grayscale(1) contrast(1.06) brightness(.72); }
.ex-explore-bg::after { background: linear-gradient(180deg, rgba(5, 5, 5, .5) 0%, rgba(5, 5, 5, .3) 40%, #050505 96%); }
/* 贰 · 鬼当铺：古旧当铺与幽绿鬼火灯笼 */
.ex-pawn-bg img { object-position: center 55%; transform: scale(1.03); filter: saturate(1.08) contrast(1.06) brightness(.94); animation: exHeroZoom 32s ease-in-out infinite alternate; }
.ex-pawn-bg::after {
  background:
    linear-gradient(180deg, rgba(4, 7, 6, .84) 0%, rgba(4, 7, 6, .1) 28%, rgba(4, 7, 6, .42) 60%, #050807 100%),
    radial-gradient(70% 72% at 20% 58%, rgba(2, 6, 4, .88), transparent 72%);
}
/* 叁 · 禁忌高危鬼域：暗调高危场景 */
.ex-taboo-bg img { object-position: center 28%; opacity: .44; filter: contrast(1.06) brightness(.8); }
.ex-taboo-bg::after {
  background:
    linear-gradient(180deg, #060303 0%, rgba(6, 3, 3, .38) 22%, rgba(6, 3, 3, .55) 55%, #060303 96%),
    radial-gradient(70% 60% at 50% 20%, transparent 30%, rgba(6, 3, 3, .78) 100%);
}

.giant-num {
  position: absolute; right: -14px; top: -52px; z-index: -1; pointer-events: none; user-select: none;
  font-family: var(--ex-display); font-size: clamp(150px, 21vw, 300px); font-weight: 900; line-height: 1;
  color: rgba(233, 228, 216, .035); letter-spacing: 0;
}
.giant-num.green { color: rgba(114, 255, 182, .045); }
.giant-num.red { color: rgba(255, 65, 54, .055); }

.sec-head { position: relative; margin-bottom: 44px; max-width: 880px; }
.sec-kicker {
  display: flex; align-items: center; gap: 14px; font-family: var(--ex-latin); font-size: 11.5px;
  letter-spacing: .4em; color: var(--acc); margin-bottom: 14px; flex-wrap: wrap;
}
.sec-kicker .cn { font-family: var(--ex-serif); letter-spacing: .2em; font-weight: 700; }
.sec-kicker::before { content: ""; width: 34px; height: 1px; background: currentColor; flex-shrink: 0; }
.sec-title { font-size: clamp(38px, 5.4vw, 74px); font-weight: 900; letter-spacing: .08em; line-height: 1.12; margin-bottom: 8px; color: var(--ex-paper); }
.sec-en { font-family: var(--ex-latin); letter-spacing: .42em; font-size: 11.5px; color: var(--ex-muted); margin-bottom: 20px; }
.sec-desc { font-size: 16px; line-height: 2.05; color: #bcb7ab; max-width: 740px; }
.sec-desc strong { color: #ece7db; font-weight: 700; }
.chips { display: flex; flex-wrap: wrap; gap: 10px; margin-top: 22px; }
.chip { font-size: 12.5px; letter-spacing: .16em; padding: 6px 14px; border: 1px solid rgba(233, 228, 216, .22); color: #b9b4a8; background: rgba(255, 255, 255, .02); }

/* 数字统计 */
.stats { display: grid; grid-template-columns: repeat(4, 1fr); border-top: 1px solid var(--ex-line); border-bottom: 1px solid var(--ex-line); margin: 0 0 16px; }
.stat { padding: 22px 24px; border-right: 1px solid var(--ex-line); }
.stat:first-child { padding-left: 0; }
.stat:last-child { border-right: 0; }
.stat b { display: block; font-family: var(--ex-display); font-size: 42px; line-height: 1.1; color: #f2eee4; letter-spacing: .04em; font-weight: 400; }
.stat span { display: block; font-size: 12.5px; letter-spacing: .22em; color: var(--ex-muted); margin-top: 6px; }
.stat-note { font-size: 12.5px; color: #77726a; margin: 0 0 44px; letter-spacing: .05em; line-height: 1.9; }

/* ============================================================
   壹 · 可探索鬼域
   ============================================================ */
.domains { display: grid; grid-template-columns: repeat(3, 1fr); gap: 22px; }
.domain {
  position: relative; display: flex; flex-direction: column; outline: none; cursor: pointer; overflow: hidden;
  border: 1px solid var(--ex-line); background: linear-gradient(180deg, rgba(20, 20, 19, .92), rgba(10, 10, 10, .94));
  padding: 26px 26px 20px;
  transition: transform .45s cubic-bezier(.2, .8, .2, 1), border-color .45s, box-shadow .45s;
}
.domain::before {
  content: ""; position: absolute; left: 0; top: 0; right: 0; height: 1px; opacity: 0; transition: opacity .45s;
  background: linear-gradient(90deg, transparent, rgba(233, 228, 216, .55), transparent);
}
.domain:hover, .domain:focus-visible { transform: translateY(-6px); border-color: rgba(233, 228, 216, .45); box-shadow: 0 28px 60px -24px rgba(0, 0, 0, .95); }
.domain:hover::before, .domain:focus-visible::before { opacity: 1; }
.domain:focus-visible { outline: 2px solid var(--ex-red-b); outline-offset: 3px; }
.domain.contracted { border-color: rgba(193, 29, 34, .62); }
.d-top { display: flex; justify-content: space-between; align-items: center; gap: 10px; }
.idx { font-family: var(--ex-latin); font-size: 11.5px; letter-spacing: .3em; color: #6f6a61; }
.badge { font-size: 12px; letter-spacing: .14em; padding: 3px 10px; border: 1px solid; white-space: nowrap; }
.badge.c { color: #cfd8d0; border-color: rgba(200, 210, 200, .38); }
.badge.b { color: #ffb347; border-color: rgba(255, 170, 60, .48); background: rgba(255, 150, 40, .06); }
.badge.a, .badge.s { color: #ff7a70; border-color: rgba(255, 65, 54, .5); background: rgba(168, 23, 27, .14); }
.badge.d { color: #9fc4a8; border-color: rgba(127, 156, 134, .4); }
.badge.t { color: #ffcf6e; border-color: rgba(255, 207, 110, .45); }
.domain h3 { font-size: clamp(18px, 1.5vw, 21px); font-weight: 800; letter-spacing: .04em; margin: 20px 0 6px; color: #f2eee4; line-height: 1.45; text-wrap: balance; }
.domain .alias { font-size: 13px; color: var(--ex-muted); letter-spacing: .1em; }
.domain .d-desc {
  font-size: 13.8px; line-height: 1.95; color: #a9a498; margin: 15px 0 12px; flex: 1;
  display: -webkit-box; -webkit-line-clamp: 3; -webkit-box-orient: vertical; overflow: hidden;
}
.domain .d-loc { font-size: 11.5px; color: #6f6a61; letter-spacing: .06em; margin-bottom: 12px; }
.domain .d-meta {
  display: flex; justify-content: space-between; gap: 10px; border-top: 1px dashed rgba(255, 255, 255, .13);
  padding-top: 13px; font-size: 12px; color: #8d887d; letter-spacing: .08em;
}
.d-status { color: #b9b4a8; }
.d-status.st-contracted, .d-status.st-cleared { color: var(--ex-green); }
.d-status.st-attempted { color: var(--ex-gold); }
.d-status.st-danger { color: #ff7a70; }
.domain .d-foot { display: flex; justify-content: space-between; align-items: center; margin-top: 14px; font-size: 12.5px; letter-spacing: .14em; color: #8d887d; }
.domain .go { color: var(--ex-paper); font-size: 13px; letter-spacing: .2em; transition: .3s; }
.domain .go i { font-style: normal; display: inline-block; transition: transform .3s; }
.domain:hover .go { color: var(--ex-red-b); }
.domain:hover .go i { transform: translateX(5px); }
.domain .stamp {
  position: absolute; top: 16px; right: 58px; pointer-events: none;
  border: 2px solid var(--ex-red-b); color: var(--ex-red-b); font-weight: 900; padding: 3px 9px;
  transform: rotate(7deg); letter-spacing: .16em; font-size: 13px; background: rgba(10, 6, 6, .6);
}

/* ============================================================
   贰 · 鬼当铺
   ============================================================ */
.s-pawn .sec-title.brush {
  font-family: var(--ex-brush); font-weight: 400; font-size: clamp(56px, 8vw, 108px);
  line-height: 1.05; letter-spacing: .06em; color: #ecfff4;
  text-shadow: 0 0 26px rgba(90, 255, 170, .42), 0 0 90px rgba(40, 200, 120, .3), 0 4px 0 rgba(0, 0, 0, .5);
  margin-top: 4px;
}
.s-pawn .sec-desc { color: #cfe6d8; }
.s-pawn .chip { border-color: rgba(114, 255, 182, .3); color: #a9e6c5; }

.pawn-lore { display: grid; grid-template-columns: 1.05fr .95fr; gap: 64px; padding: 6px 0 64px; align-items: start; }
.lore-lead { font-size: clamp(19px, 2vw, 24px); line-height: 1.95; font-weight: 600; letter-spacing: .03em; color: #e6efe9; margin-bottom: 24px; }
.lore-lead em { font-style: normal; color: #7dffb6; }
.lore-p { font-size: 15px; line-height: 2.1; color: #a9b8ae; margin-bottom: 15px; }
.lore-p strong { color: #e6efe9; font-weight: 700; }
.lore-warn {
  margin-top: 22px; padding: 16px 20px; border-left: 3px solid #2bd47f;
  background: linear-gradient(90deg, rgba(25, 120, 75, .24), transparent);
  color: #d9ffe9; font-weight: 700; letter-spacing: .08em; font-size: 15px; line-height: 1.9;
}
.pawn-rules {
  position: relative; border: 1px solid rgba(114, 255, 182, .22); padding: 36px 34px 24px;
  background: linear-gradient(180deg, rgba(12, 26, 20, .78), rgba(7, 12, 10, .78));
}
.pawn-rules::before {
  content: "当铺规矩"; position: absolute; top: -11px; left: 28px; padding: 0 12px;
  background: #050807; color: #7dffb6; font-size: 12px; letter-spacing: .34em; font-weight: 700;
}
.pr-item { display: grid; grid-template-columns: 48px 1fr; gap: 16px; padding: 17px 0; border-bottom: 1px dashed rgba(114, 255, 182, .16); }
.pr-item:last-child { border-bottom: 0; padding-bottom: 4px; }
.pr-no { font-family: var(--ex-display); font-size: 26px; color: #2bd47f; line-height: 1.2; }
.pr-item h4 { font-size: 17px; letter-spacing: .14em; color: #eafff2; margin-bottom: 4px; font-weight: 800; }
.pr-item p { font-size: 13.5px; line-height: 1.9; color: #9db3a5; }

/* 柜台 */
.counter {
  position: relative; border: 1px solid rgba(114, 255, 182, .26);
  background: linear-gradient(180deg, rgba(10, 20, 16, .94), rgba(6, 10, 8, .97));
  box-shadow: 0 40px 100px -40px rgba(30, 200, 120, .18);
}
.counter::before, .counter::after { content: ""; position: absolute; width: 26px; height: 26px; border: 2px solid #2bd47f; pointer-events: none; z-index: 3; }
.counter::before { top: -2px; left: -2px; border-right: 0; border-bottom: 0; }
.counter::after { bottom: -2px; right: -2px; border-left: 0; border-top: 0; }
.counter-head {
  display: flex; justify-content: space-between; align-items: center; gap: 16px; flex-wrap: wrap;
  padding: 18px 28px; border-bottom: 1px solid rgba(114, 255, 182, .18);
}
.counter-title { display: flex; align-items: center; gap: 14px; font-weight: 800; letter-spacing: .28em; font-size: 16px; color: #e9fff3; }
.lantern-dot { width: 9px; height: 9px; border-radius: 50%; background: #4dff9f; box-shadow: 0 0 12px 3px rgba(77, 255, 159, .7); animation: blink 2.4s infinite; flex-shrink: 0; }
@keyframes blink { 0%, 100% { opacity: 1; } 50% { opacity: .25; } }
.counter-status { font-family: var(--ex-latin); font-size: 11px; letter-spacing: .3em; color: #6ea88a; }
.counter-status b { color: #4dff9f; font-weight: 600; margin-left: 8px; animation: blink 3.1s infinite; }
.cs-coins { font-family: var(--ex-serif); letter-spacing: .12em; color: #6ea88a; margin-left: 6px; }

.counter-body { display: grid; grid-template-columns: 5fr 7fr; }
.c-col { padding: 30px 30px 34px; min-width: 0; }
.c-col.left { border-right: 1px solid rgba(114, 255, 182, .16); }
.c-step { font-size: 13px; letter-spacing: .3em; color: #7dffb6; font-weight: 700; margin-bottom: 18px; display: flex; align-items: center; gap: 10px; }
.c-step i { font-style: normal; font-family: var(--ex-display); font-size: 21px; letter-spacing: 0; }

.ptabs { display: flex; border: 1px solid rgba(114, 255, 182, .22); margin-bottom: 20px; }
.ptab { flex: 1; padding: 11px 4px; background: transparent; border: 0; border-right: 1px solid rgba(114, 255, 182, .18); cursor: pointer; text-align: center; transition: .3s; color: #93a99b; font-family: inherit; }
.ptab:last-child { border-right: 0; }
.ptab b { display: block; font-size: 15px; letter-spacing: .18em; color: inherit; font-weight: 700; }
.ptab span { display: block; font-size: 10.5px; letter-spacing: .08em; color: #5d7768; margin-top: 2px; }
.ptab.active { background: rgba(45, 200, 125, .16); color: #eafff2; }
.ptab.active span { color: #7dffb6; }
.ptab:hover { color: #eafff2; }

.opts { display: flex; flex-direction: column; gap: 10px; }
.opt { position: relative; text-align: left; padding: 15px 17px; border: 1px solid rgba(114, 255, 182, .16); background: rgba(255, 255, 255, .015); cursor: pointer; transition: .3s; color: inherit; width: 100%; font-family: inherit; }
.opt:hover { border-color: rgba(114, 255, 182, .45); background: rgba(45, 200, 125, .06); }
.opt.selected { border-color: #3fe690; background: rgba(45, 200, 125, .12); box-shadow: inset 0 0 0 1px rgba(63, 230, 144, .35); }
.opt-top { display: flex; justify-content: space-between; align-items: center; gap: 10px; }
.opt-title { font-size: 15.5px; font-weight: 700; letter-spacing: .04em; color: #e9fff3; }
.opt-desc { font-size: 12.5px; color: #8ea397; margin-top: 4px; line-height: 1.7; }
.opt-task { font-size: 11.5px; color: #6e8579; margin-top: 6px; letter-spacing: .04em; }
.opt-task b { color: #a9e6c5; font-weight: 600; }
.opt-signed { display: inline-block; margin-top: 8px; font-size: 11px; letter-spacing: .2em; color: #ff8a80; border: 1px solid rgba(255, 106, 92, .5); padding: 1px 8px; }
.opt-empty { padding: 24px 10px; text-align: center; color: #6e8579; font-size: 13px; letter-spacing: .1em; }
.vtag { font-size: 11px; padding: 2px 8px; border: 1px solid; letter-spacing: .14em; white-space: nowrap; flex-shrink: 0; }
.v-1 { color: #a8b5ac; border-color: rgba(168, 181, 172, .4); }
.v-2 { color: #8fe6b4; border-color: rgba(143, 230, 180, .45); }
.v-3 { color: #ffcf6e; border-color: rgba(255, 207, 110, .5); }
.v-4 { color: #ff6a5c; border-color: rgba(255, 106, 92, .55); background: rgba(255, 60, 50, .08); }
.c-foot-note { font-size: 12px; line-height: 1.9; color: #6e8579; margin-top: 18px; letter-spacing: .04em; }

/* 契约纸 */
.paper-wrap { position: relative; }
.paper {
  position: relative; overflow: hidden; min-height: 470px; padding: 28px 32px 24px; border: 1px solid #b9a77f;
  background:
    radial-gradient(120% 90% at 20% 0%, rgba(255, 255, 255, .4), transparent 55%),
    linear-gradient(160deg, #e7dcc2 0%, #d9cdb0 45%, #cabb9a 100%);
  color: #241a12; box-shadow: 0 24px 60px -18px rgba(0, 0, 0, .85), inset 0 0 60px rgba(90, 60, 20, .22);
  font-family: var(--ex-serif);
}
.paper::before { content: ""; position: absolute; inset: 9px; border: 1px solid rgba(70, 45, 20, .35); pointer-events: none; z-index: 0; }
.paper::after {
  content: ""; position: absolute; inset: 0; opacity: .12; mix-blend-mode: multiply; pointer-events: none;
  background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='220' height='220'%3E%3Cfilter id='p'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='.7' numOctaves='2' stitchTiles='stitch'/%3E%3C/filter%3E%3Crect width='220' height='220' filter='url(%23p)' opacity='.8'/%3E%3C/svg%3E");
}
.paper-empty { position: relative; z-index: 1; display: flex; flex-direction: column; align-items: center; justify-content: center; text-align: center; gap: 14px; color: #6d5638; min-height: 404px; font-size: 14.5px; letter-spacing: .14em; line-height: 1.9; }
.paper-empty .pe-big { font-family: var(--ex-brush); font-size: 56px; letter-spacing: .2em; color: #7a5f3c; line-height: 1.1; }
.paper-head { position: relative; z-index: 1; text-align: center; border-bottom: 2px solid rgba(60, 35, 15, .65); padding-bottom: 13px; margin-bottom: 14px; }
.paper-en { font-family: var(--ex-latin); font-size: 9.5px; letter-spacing: .4em; color: #6d5133; }
.paper-title { font-size: 40px; font-weight: 900; letter-spacing: .3em; padding-left: .3em; color: #2a1a0d; margin: 2px 0 1px; line-height: 1.25; }
.paper-no { font-family: var(--ex-latin); font-size: 10.5px; letter-spacing: .26em; color: #7a5c3a; }
.paper-rows { position: relative; z-index: 1; margin: 0; }
.prow { display: grid; grid-template-columns: 92px 1fr; gap: 14px; padding: 8px 0; border-bottom: 1px dashed rgba(70, 45, 20, .35); font-size: 14.5px; line-height: 1.8; }
.prow dt { color: #7a5a37; letter-spacing: .2em; font-weight: 700; font-size: 13px; padding-top: 2px; white-space: nowrap; }
.prow dd { color: #1f150c; min-width: 0; margin: 0; }
.prow dd strong { font-size: 16.5px; letter-spacing: .05em; }
.prow .pd { display: block; font-size: 12.5px; color: #5c4630; margin-top: 2px; line-height: 1.7; }
.prow.task dd { font-weight: 600; }
.prow.breach dd { color: #8c1712; font-weight: 700; }
.diff-bars { display: inline-flex; gap: 4px; vertical-align: middle; margin-right: 8px; position: relative; top: -1px; }
.diff-bars i { width: 14px; height: 6px; background: rgba(50, 30, 10, .2); }
.diff-bars i.on { background: #a8171b; }
.paper-foot { position: relative; z-index: 1; display: flex; justify-content: space-between; align-items: flex-end; gap: 16px; margin-top: 18px; }
.paper-foot .fine { font-size: 11.5px; color: #5f472e; line-height: 1.85; max-width: 260px; letter-spacing: .04em; }
.seal-tier {
  width: 92px; height: 92px; flex-shrink: 0; border: 3px double #a8171b; border-radius: 6px; color: #a8171b;
  display: flex; align-items: center; justify-content: center; font-weight: 900; font-size: 24px; letter-spacing: .04em;
  transform: rotate(-9deg); opacity: .9; box-shadow: inset 0 0 0 2px rgba(168, 23, 27, .25); mix-blend-mode: multiply;
}
.paper-actions { display: flex; gap: 16px; align-items: center; margin-top: 20px; flex-wrap: wrap; }
.btn-sign { padding: 15px 34px; background: #a8171b; color: #fff; border: 1px solid #a8171b; font-family: inherit; font-weight: 800; letter-spacing: .24em; cursor: pointer; transition: .3s; font-size: 14.5px; }
.btn-sign:hover:not(:disabled) { background: #c51f24; }
.btn-sign:disabled { background: #222b27; border-color: #2a332e; color: #6e7a73; cursor: not-allowed; }
.btn-reset { background: transparent; border: 0; color: #8ea397; font-family: inherit; font-size: 13px; letter-spacing: .18em; cursor: pointer; text-decoration: underline; text-underline-offset: 4px; padding: 6px 0; }
.btn-reset:hover { color: #d9ffe9; }

/* 已立契约 / 账簿 */
.signed-wrap { border-top: 1px dashed rgba(114, 255, 182, .22); padding: 22px 30px 26px; }
.signed-h { font-size: 12.5px; letter-spacing: .28em; color: #7dffb6; margin-bottom: 12px; font-weight: 700; }
.signed-h span { font-family: var(--ex-latin); margin-left: 6px; color: #ff8a80; }
.signed-empty { font-size: 13.5px; color: #71857a; letter-spacing: .08em; }
.signed-list { display: flex; flex-direction: column; }
.signed-row {
  display: flex; gap: 14px; align-items: center; justify-content: space-between; flex-wrap: wrap;
  padding: 12px 0; border-bottom: 1px solid rgba(114, 255, 182, .1); font-size: 13.5px; color: #cfe4d6; line-height: 1.8;
}
.signed-row:last-child { border-bottom: 0; }
.sr-main { display: flex; align-items: baseline; gap: 8px; flex-wrap: wrap; min-width: 0; flex: 1; }
.sr-main b { font-family: var(--ex-display); color: #7dffb6; font-weight: 400; }
.sr-name { color: #e9fff3; font-weight: 600; letter-spacing: .04em; }
.sr-task { font-size: 12px; color: #7f9889; letter-spacing: .03em; }
.sr-state { color: #ff8a80; letter-spacing: .14em; font-size: 12px; white-space: nowrap; }
.sr-state.sr-已完成 { color: #72ffb6; }
.sr-state.sr-已违约 { color: #ff5a4f; }
.sr-actions { display: flex; gap: 8px; flex-shrink: 0; }
.sr-btn { padding: 6px 14px; font-family: inherit; font-size: 12px; letter-spacing: .14em; cursor: pointer; border: 1px solid; background: transparent; transition: .25s; }
.sr-btn.ok { color: #c9ffe4; border-color: rgba(114, 255, 182, .5); background: rgba(45, 200, 125, .12); }
.sr-btn.ok:hover:not(:disabled) { background: rgba(45, 200, 125, .26); }
.sr-btn.bad { color: #ff8a80; border-color: rgba(255, 106, 92, .45); }
.sr-btn.bad:hover:not(:disabled) { background: rgba(168, 23, 27, .3); }
.sr-btn:disabled { opacity: .4; cursor: not-allowed; }
.sr-done { font-size: 12px; color: #71857a; letter-spacing: .1em; white-space: nowrap; }

/* ============================================================
   叁 · 禁忌高危鬼域
   ============================================================ */
.s-taboo .sec-title { color: #f6ecec; text-shadow: 0 0 60px rgba(255, 40, 25, .4); }
.s-taboo .sec-desc { color: #c9b3b0; }
.s-taboo .sec-desc strong { color: #f6e9e7; }
.s-taboo .chip { border-color: rgba(255, 65, 54, .35); color: #e6b1ab; }
.s-taboo .chip.hot { border-color: rgba(255, 65, 54, .65); color: #ff8a80; background: rgba(150, 15, 10, .25); }

.warn-strip {
  position: relative; margin: 0 0 42px; padding: 24px 28px; display: flex; align-items: center; gap: 18px; flex-wrap: wrap;
  background: linear-gradient(90deg, rgba(160, 20, 22, .36), rgba(40, 6, 6, .62) 60%, rgba(10, 3, 3, .5));
}
.warn-strip::before, .warn-strip::after {
  content: ""; position: absolute; left: 0; right: 0; height: 6px;
  background: repeating-linear-gradient(-45deg, #c11d22 0 14px, #0a0303 14px 28px);
}
.warn-strip::before { top: 0; }
.warn-strip::after { bottom: 0; }
.warn-strip svg { width: 32px; height: 32px; color: #ff4136; flex-shrink: 0; }
.warn-strip b { font-size: 19px; letter-spacing: .22em; color: #ff5a4f; font-weight: 900; }
.warn-strip span { font-size: 13.5px; letter-spacing: .12em; color: #e0b9b5; }

.forbids { display: flex; flex-direction: column; gap: 18px; }
.forbid {
  position: relative; display: grid; grid-template-columns: 290px 1fr 230px; gap: 34px; align-items: center; cursor: pointer;
  padding: 34px; overflow: hidden; border: 1px solid rgba(255, 65, 54, .22);
  background: linear-gradient(90deg, rgba(36, 8, 8, .84), rgba(10, 5, 5, .74));
  transition: border-color .4s, transform .4s, box-shadow .4s;
}
.forbid::before { content: ""; position: absolute; left: 0; top: 0; bottom: 0; width: 3px; background: linear-gradient(180deg, #ff4136, #5a0a0a); }
.forbid:hover { border-color: rgba(255, 65, 54, .58); transform: translateX(6px); box-shadow: -20px 0 60px -30px rgba(255, 40, 30, .55); }
.forbid-code { font-family: var(--ex-latin); font-size: 11px; letter-spacing: .3em; color: #a5605b; margin-bottom: 10px; }
.forbid-name {
  font-family: var(--ex-brush); font-size: clamp(42px, 4.4vw, 66px); line-height: 1.08; letter-spacing: .06em;
  color: #f6e9e7; text-shadow: 0 0 34px rgba(255, 50, 35, .36);
}
.forbid-rating { display: inline-flex; align-items: center; gap: 8px; margin-top: 14px; font-size: 12.5px; letter-spacing: .2em; color: #ff8a80; border: 1px solid rgba(255, 65, 54, .45); padding: 4px 11px; background: rgba(150, 15, 10, .25); }
.forbid-event { margin-top: 12px; font-size: 11.5px; letter-spacing: .08em; color: #a5605b; line-height: 1.8; }
.forbid-alias { font-size: 11.5px; letter-spacing: .08em; color: #a5605b; line-height: 1.8; }
.forbid-alias span { display: block; }
.forbid-mid { min-width: 0; }
.forbid-desc { font-size: 15px; line-height: 2.02; color: #cdb7b4; margin-bottom: 16px; }
.rewards { display: flex; flex-direction: column; gap: 8px; }
.rewards-h { font-size: 11.5px; letter-spacing: .3em; color: #ffb46a; margin-bottom: 2px; font-weight: 700; }
.reward { font-size: 13.5px; color: #f3e2c4; display: flex; gap: 10px; align-items: baseline; letter-spacing: .03em; line-height: 1.8; }
.reward::before { content: "◆"; color: #ffb46a; font-size: 8px; flex-shrink: 0; position: relative; top: -2px; }
.forbid-right {
  display: flex; flex-direction: column; align-items: flex-end; text-align: right; gap: 14px;
  border-left: 1px dashed rgba(255, 65, 54, .22); padding-left: 28px; justify-content: center; align-self: stretch;
}
.surv b { display: block; font-family: var(--ex-display); font-size: 42px; line-height: 1.05; color: #ff5a4f; letter-spacing: .02em; font-weight: 400; }
.surv span { display: block; font-size: 11.5px; letter-spacing: .24em; color: #a5605b; margin-top: 4px; }
.dlabel { font-size: 11px; letter-spacing: .26em; color: #a5605b; margin-bottom: 6px; }
.danger-bars { display: flex; gap: 5px; justify-content: flex-end; }
.danger-bars i { width: 18px; height: 4px; background: rgba(255, 65, 54, .18); }
.danger-bars i.on { background: #ff4136; box-shadow: 0 0 8px rgba(255, 65, 54, .7); }
.btn-forbid {
  border: 1px solid #ff4136; color: #ffd7d3; background: rgba(150, 15, 10, .25); padding: 12px 26px;
  letter-spacing: .24em; font-size: 13px; font-weight: 800; cursor: pointer; transition: .3s; font-family: inherit;
}
.btn-forbid:hover:not(:disabled) { background: #c11d22; color: #fff; }
.btn-forbid:disabled { opacity: .45; cursor: not-allowed; }
.forbid-state { font-size: 11.5px; letter-spacing: .16em; color: #a5605b; }
.forbid-state.st-contracted, .forbid-state.st-cleared { color: #ff8a80; }
.forbid-state.st-attempted { color: #ffb347; }

.s03-outro { position: relative; margin-top: 54px; padding-top: 34px; border-top: 1px solid rgba(255, 65, 54, .2); display: flex; justify-content: space-between; align-items: center; gap: 24px; flex-wrap: wrap; }
.s03-outro p { font-size: clamp(18px, 2.1vw, 24px); font-weight: 700; letter-spacing: .12em; color: #e8cfcc; }
.s03-outro p em { font-style: normal; color: #ff5a4f; }
.seal-feng {
  width: 74px; height: 74px; flex-shrink: 0; border: 3px double #c11d22; border-radius: 5px; color: #e0352b;
  font-family: var(--ex-brush); font-size: 42px; display: flex; align-items: center; justify-content: center;
  transform: rotate(-8deg); opacity: .9; box-shadow: inset 0 0 0 2px rgba(193, 29, 34, .25);
}

/* ============================================================
   弹层
   ============================================================ */
.ex-mask {
  position: fixed; inset: 0; z-index: 60; display: flex; align-items: center; justify-content: center; padding: 22px;
  background: rgba(2, 2, 2, .86); backdrop-filter: blur(8px); -webkit-backdrop-filter: blur(8px);
}
.ex-modal {
  position: relative; width: min(880px, 100%); max-height: 88vh; overflow-y: auto; overscroll-behavior: contain;
  background: #0c0b0a; border: 1px solid rgba(233, 228, 216, .22); padding: 42px 44px 34px;
  box-shadow: 0 40px 120px rgba(0, 0, 0, .92); color: var(--ex-paper); font-family: var(--ex-serif);
  animation: modalIn .38s cubic-bezier(.2, .8, .2, 1) both; text-align: left;
}
@keyframes modalIn { from { opacity: 0; transform: translateY(18px) scale(.985); } to { opacity: 1; transform: none; } }
.ex-x {
  position: absolute; top: 14px; right: 14px; width: 38px; height: 38px; z-index: 5;
  border: 1px solid rgba(233, 228, 216, .2); background: transparent; color: #bcb7ab; font-size: 20px; line-height: 1; cursor: pointer; transition: .3s;
}
.ex-x:hover { border-color: var(--ex-red-b); color: var(--ex-red-b); transform: rotate(90deg); }

/* 档案弹窗 */
.dm-top { display: flex; align-items: center; gap: 12px; flex-wrap: wrap; padding-right: 44px; margin-bottom: 16px; font-family: var(--ex-latin); font-size: 11px; letter-spacing: .26em; color: var(--ex-muted); }
.dm-top .lv { font-family: var(--ex-serif); padding: 3px 10px; letter-spacing: .16em; font-size: 12px; border: 1px solid; }
.dm-top .lv.c { color: #cfd8d0; border-color: rgba(200, 210, 200, .35); }
.dm-top .lv.b { color: #ffb347; border-color: rgba(255, 170, 60, .42); }
.dm-top .lv.a, .dm-top .lv.s { color: #ff7a70; border-color: rgba(255, 65, 54, .48); }
.dm-top .lv.d { color: #9fc4a8; border-color: rgba(127, 156, 134, .4); }
.dm-state { font-family: var(--ex-serif); font-size: 11.5px; letter-spacing: .12em; color: #b9b4a8; }
.dm-state.st-contracted, .dm-state.st-cleared { color: var(--ex-green); }
.dm-title { font-size: clamp(30px, 4vw, 46px); font-weight: 900; letter-spacing: .08em; line-height: 1.18; color: #f2eee4; }
.dm-alias { font-size: 13.5px; color: var(--ex-muted); letter-spacing: .2em; margin: 10px 0 22px; }
.dm-desc { font-size: 15px; line-height: 2.05; color: #c2bdb1; padding-left: 18px; border-left: 2px solid rgba(193, 29, 34, .75); margin-bottom: 28px; }
.dm-sec-h { display: flex; align-items: center; gap: 12px; font-size: 13px; letter-spacing: .3em; color: #9a958a; margin: 0 0 14px; font-weight: 700; }
.dm-sec-h::after { content: ""; flex: 1; height: 1px; background: var(--ex-line); }
.ghost { border: 1px solid rgba(233, 228, 216, .14); padding: 20px 22px; background: rgba(255, 255, 255, .015); }
.ghost-head { display: flex; justify-content: space-between; align-items: center; gap: 12px; margin-bottom: 12px; flex-wrap: wrap; }
.ghost-name { font-size: 19px; font-weight: 800; letter-spacing: .08em; color: #f1ede3; }
.ghost-tier { font-size: 11.5px; letter-spacing: .2em; color: #9a958a; border: 1px solid rgba(233, 228, 216, .22); padding: 2px 10px; }
.rule-list { display: grid; gap: 11px; border-top: 1px dashed rgba(233, 228, 216, .15); padding-top: 14px; margin: 0; }
.rule-item { display: grid; grid-template-columns: 88px 1fr; gap: 14px; font-size: 14px; line-height: 1.9; }
.rule-item dt { color: var(--ex-red-b); letter-spacing: .18em; font-weight: 700; font-size: 12.5px; padding-top: 3px; white-space: nowrap; }
.rule-item dd { color: #d8d3c7; margin: 0; }
.dm-actions { display: flex; gap: 14px; align-items: center; flex-wrap: wrap; margin-top: 26px; padding-top: 22px; border-top: 1px solid var(--ex-line); }
.dm-hint { font-size: 12px; color: #77726a; letter-spacing: .05em; margin-top: 0; line-height: 1.9; }

.btn {
  display: inline-flex; align-items: center; justify-content: center; gap: 10px; padding: 12px 24px;
  font-family: var(--ex-serif); font-weight: 700; letter-spacing: .2em; font-size: 13.5px; white-space: nowrap;
  border: 1px solid rgba(233, 228, 216, .3); cursor: pointer; background: transparent; color: var(--ex-paper); transition: .3s;
}
.btn:hover:not(:disabled) { border-color: var(--ex-paper); background: rgba(255, 255, 255, .05); }
.btn:disabled { opacity: .32; cursor: not-allowed; }
.btn-red { background: var(--ex-red); border-color: var(--ex-red); color: #fff; }
.btn-red:hover:not(:disabled) { background: #c51f24; border-color: #c51f24; }
.btn-ghost { border-color: rgba(233, 228, 216, .3); }

/* 禁忌弹窗 */
.modal-forbid { background: #0b0404; border-color: rgba(255, 65, 54, .45); }
.fm-top { font-family: var(--ex-latin); font-size: 11.5px; letter-spacing: .42em; color: #ff4136; margin-bottom: 16px; }
.fm-title { font-family: var(--ex-brush); font-size: clamp(52px, 7vw, 78px); line-height: 1.05; color: #f6e9e7; text-shadow: 0 0 40px rgba(255, 40, 25, .4); letter-spacing: .06em; }
.fm-meta { display: flex; gap: 10px; flex-wrap: wrap; margin: 14px 0 22px; }
.fm-meta span { font-size: 12px; letter-spacing: .18em; padding: 3px 10px; border: 1px solid rgba(255, 65, 54, .4); color: #ff8a80; }
.fm-desc { font-size: 15px; line-height: 2.05; color: #d2bdbc; padding-left: 18px; border-left: 2px solid rgba(255, 65, 54, .75); margin-bottom: 24px; }
.fm-box { border: 1px solid rgba(255, 65, 54, .22); background: rgba(120, 15, 10, .12); padding: 6px 22px; margin-bottom: 24px; }
.fm-row { display: grid; grid-template-columns: 64px 1fr; gap: 14px; padding: 14px 0; border-bottom: 1px dashed rgba(255, 65, 54, .2); font-size: 14px; line-height: 1.9; }
.fm-row:last-child { border-bottom: 0; }
.fm-row > span { color: #ff8a80; letter-spacing: .22em; font-size: 12.5px; font-weight: 700; padding-top: 3px; white-space: nowrap; }
.fm-row ul { list-style: none; display: grid; gap: 6px; margin: 0; padding: 0; }
.fm-row li { color: #f3e2c4; padding-left: 16px; position: relative; }
.fm-row li::before { content: "◆"; position: absolute; left: 0; top: 6px; font-size: 8px; color: #ffb46a; }
.fm-row p { color: #e0c9c6; margin: 0; }
.fm-actions { display: flex; gap: 14px; align-items: stretch; flex-wrap: wrap; }
.btn-hold {
  flex: 1; min-width: 200px; padding: 16px 20px; border: 1px solid #ff4136; cursor: pointer; font-family: var(--ex-serif);
  background: linear-gradient(90deg, rgba(255, 65, 54, .26), rgba(120, 15, 10, .32));
  color: #ffd7d3; font-weight: 800; letter-spacing: .28em; font-size: 14.5px; transition: .3s;
}
.btn-hold:hover:not(:disabled) { background: #c11d22; color: #fff; }
.btn-hold:disabled { opacity: .45; cursor: not-allowed; }
.fm-hint { font-size: 12px; color: #8a5f5b; letter-spacing: .08em; margin-top: 14px; text-align: center; line-height: 1.8; }

/* ============================================================
   响应式
   ============================================================ */
@media (max-width: 1080px) {
  .forbid { grid-template-columns: 1fr; gap: 22px; }
  .forbid-right {
    flex-direction: row; align-items: center; justify-content: space-between; flex-wrap: wrap;
    border-left: 0; border-top: 1px dashed rgba(255, 65, 54, .22); padding: 18px 0 0; width: 100%; text-align: left;
  }
  .danger-bars { justify-content: flex-start; }
  .pawn-lore { gap: 40px; }
}
@media (max-width: 960px) {
  .domains { grid-template-columns: repeat(2, 1fr); }
  .portals { grid-template-columns: 1fr; }
  .portal p { min-height: 0; }
  .pawn-lore { grid-template-columns: 1fr; }
  .counter-body { grid-template-columns: 1fr; }
  .c-col.left { border-right: 0; border-bottom: 1px solid rgba(114, 255, 182, .16); }
  .ex-sec { padding: 64px 0 76px; }
  .giant-num { top: -34px; }
}
@media (max-width: 640px) {
  .ex-container { width: calc(100% - 28px); }
  .domains { grid-template-columns: 1fr; }
  .ex-hero { padding: 36px 0 22px; }
  .hero-eyebrow-row { align-items: flex-start; flex-direction: column; gap: 10px; }
  .laws { width: 100%; }
  .law { width: 100%; padding: 11px 0; border-right: 0; border-bottom: 1px solid var(--ex-line); }
  .law:last-child { border-bottom: 0; }
  .stats { grid-template-columns: repeat(2, 1fr); }
  .stat { padding: 16px 14px; }
  .stat:first-child { padding-left: 14px; }
  .stat:nth-child(2) { border-right: 0; }
  .stat:nth-child(-n+2) { border-bottom: 1px solid var(--ex-line); }
  .c-col { padding: 22px 18px 26px; }
  .counter-head { padding: 14px 18px; }
  .signed-wrap { padding: 18px 18px 22px; }
  .paper { padding: 22px 18px 20px; min-height: 0; }
  .paper-empty { min-height: 300px; }
  .paper-title { font-size: 32px; }
  .prow { grid-template-columns: 70px 1fr; gap: 10px; font-size: 13.5px; }
  .prow dt { font-size: 12px; letter-spacing: .12em; }
  .seal-tier { width: 74px; height: 74px; font-size: 20px; }
  .btn-sign { width: 100%; }
  .ex-modal { padding: 30px 20px 24px; }
  .dm-desc { font-size: 14px; }
  .rule-item { grid-template-columns: 1fr; gap: 2px; }
  .forbid { padding: 24px 20px; }
  .forbid-right { justify-content: flex-start; column-gap: 22px; row-gap: 14px; }
  .warn-strip { padding: 20px 16px; }
  .ptab b { font-size: 13.5px; letter-spacing: .1em; }
  .ptab span { font-size: 9.5px; }
}
@media (prefers-reduced-motion: reduce) {
  .ex-grain, .ex-ash i, .ex-hero h1 .g, .lantern-dot, .counter-status b, .ex-sec { animation: none !important; }
}
</style>
