<template>
  <div class="gx-page settings-page">
    <SectNav active="settings" :username="username" @nav="k => emit('nav', k)" @logout="emit('logout')" />

    <header class="gx-hero">
      <div>
        <h1>核心设定</h1>
        <p>驭诡局调查员生存手册 —— 理解规则，才能活着离开鬼域</p>
      </div>
      <div class="gx-hero-actions">
        <span class="manual-code">MANUAL / GX-000</span>
      </div>
    </header>

    <section class="gx-panel manual-intro">
      <div>
        <span class="eyebrow">调查员须知</span>
        <h2>力量不是馈赠，侵蚀也从不归还。</h2>
        <p>诡物、卷宗与物资都只是生存工具。任何对抗诡异的行为都会推动侵蚀；当侵蚀达到 100%，本次行动立即终结。</p>
      </div>
      <div class="intro-index" aria-label="设定章节">
        <button v-for="(item, index) in chapters" :key="item.id" type="button" @click="scrollTo(item.id)">
          <span>0{{ index + 1 }}</span>{{ item.short }}
        </button>
      </div>
    </section>

    <!-- 一、侵蚀与灵异平衡 -->
    <section id="erosion" class="manual-section">
      <div class="section-heading">
        <span class="section-no">01</span>
        <div><h2>侵蚀与灵异平衡</h2><p>最核心的生存约束</p></div>
        <button type="button" class="gx-btn gx-btn-sm section-link" @click="go('status')">查看个人状态</button>
      </div>

      <div class="gx-cols">
        <div class="gx-panel">
          <div class="gx-panel-title">侵蚀规则 <span class="gx-sub">不可逆 · 可短暂压制</span></div>
          <ul class="rule-list">
            <li><b>侵蚀来源</b><span>进入鬼域、触碰诡物、动用灵异力量都会推动侵蚀上涨。</span></li>
            <li><b>满值终结</b><span>侵蚀达到 100% 时直接鬼化，本局行动终结，无法继续正常结算。</span></li>
            <li><b>暂时压制</b><span>据点休息每次降低 6% 侵蚀、冷却 10 分钟，侵蚀达到 70% 后无效；药剂与休整都不能根除鬼化倾向。</span></li>
            <li><b>回溯保命</b><span>意识锚点是唯一的回溯保命手段，数量稀少，必须留到真正致命的时刻。</span></li>
          </ul>
          <div class="danger-note">警告：侵蚀归零不代表安全。药剂消退或再次动用灵异力量后，侵蚀仍会继续。</div>
        </div>

        <div class="gx-panel">
          <div class="gx-panel-title">灵异平衡 <span class="gx-sub">多诡互相牵制</span></div>
          <div class="balance-flow">
            <div><span>单诡驾驭</span><b>侵蚀按诡物速率累积</b></div>
            <i>→</i>
            <div><span>属性制衡</span><b>互相牵制，降低增速</b></div>
            <i>→</i>
            <div class="flow-danger"><span>搭配失衡</span><b>冲突反噬，侵蚀爆发</b></div>
          </div>
          <ul class="rule-list compact">
            <li><b>稳定</b><span>存在有效制衡关系，多诡共同驾驭时侵蚀增速下降。</span></li>
            <li><b>波动</b><span>尚无制衡，单件诡物的侵蚀速率占据主导。</span></li>
            <li><b>临界 / 失控</b><span>冲突对增多或总增速过高，必须立即封存冲突诡物。</span></li>
          </ul>
          <button type="button" class="gx-btn gx-btn-sm section-link" @click="go('relic')">调整驾驭组合</button>
        </div>
      </div>
    </section>

    <!-- 二、诡物系统 -->
    <section id="relics" class="manual-section">
      <div class="section-heading">
        <span class="section-no">02</span>
        <div><h2>诡物系统</h2><p>获取、制衡与存放</p></div>
        <button type="button" class="gx-btn gx-btn-sm section-link" @click="go('relic')">打开诡物仓库</button>
      </div>

      <div class="gx-panel">
        <div class="gx-panel-title">获取途径 <span class="gx-sub">每一条路都伴随代价</span></div>
        <div class="route-grid">
          <article v-for="route in acquisitionRoutes" :key="route.title" class="route-card">
            <span class="route-index">{{ route.code }}</span>
            <h3>{{ route.title }}</h3>
            <p>{{ route.desc }}</p>
            <small>{{ route.risk }}</small>
          </article>
        </div>
      </div>

      <div class="gx-cols">
        <div class="gx-panel">
          <div class="gx-panel-title">存放状态 <span class="gx-sub">仓库与驾驭列表分离</span></div>
          <div class="state-compare">
            <div><span class="compare-mark warehouse"></span><h3>诡物仓库</h3><p>存放未驾驭的诡物，拥有容量上限。仓库已满时无法继续存入。</p></div>
            <div><span class="compare-mark active"></span><h3>已驾驭列表</h3><p>同时生效的力量来源，数量有限。多件组合会实时改变侵蚀增速。</p></div>
          </div>
        </div>
        <div class="gx-panel">
          <div class="gx-panel-title">每件诡物必须核对</div>
          <div class="attribute-grid">
            <div><span>能力</span><b>它能为调查员做什么</b></div>
            <div><span>禁忌</span><b>绝对不能触发的使用条件</b></div>
            <div><span>侵蚀速率</span><b>力量对应的侵蚀代价</b></div>
            <div><span>平衡适配性</span><b>与当前驾驭组合是否冲突</b></div>
          </div>
        </div>
      </div>
    </section>

    <!-- 三、档案线索系统 -->
    <section id="archives" class="manual-section">
      <div class="section-heading">
        <span class="section-no">03</span>
        <div><h2>档案线索系统</h2><p>官方记录与个人发现必须交叉验证</p></div>
        <button type="button" class="gx-btn gx-btn-sm section-link" @click="go('archive')">调阅档案</button>
      </div>

      <div class="gx-cols">
        <div class="gx-panel source-card official">
          <div class="gx-panel-title">官方卷宗 <span class="gx-sub">系统归档 · 便于检索</span></div>
          <p>收录诡异规则、案件记录与历史委托，信息结构化、危险等级明确，是调查前的主要参考。</p>
          <div class="source-warning">但官方卷宗可能存在错误记录、污染或缺失，不能完全信任。</div>
        </div>
        <div class="gx-panel source-card personal">
          <div class="gx-panel-title">个人线索笔记 <span class="gx-sub">亲历记录 · 仅自己可见</span></div>
          <p>调查员在副本中记下的规则、异常行为与推理结果，可用于补全官方档案的盲区。</p>
          <div class="source-warning">个人笔记也可能误判，应与官方卷宗、现场线索交叉核对。</div>
        </div>
      </div>

      <div class="gx-panel verify-panel">
        <span class="verify-label">可信原则</span>
        <p>任何单一来源都不构成完整真相。优先记录可重复观察到的规则，标记矛盾之处，并在安全前提下验证。</p>
      </div>
    </section>

    <!-- 四、物资资源系统 -->
    <section id="supplies" class="manual-section">
      <div class="section-heading">
        <span class="section-no">04</span>
        <div><h2>物资资源系统</h2><p>总量有限 · 权限分级 · 慢速产出</p></div>
        <button type="button" class="gx-btn gx-btn-sm section-link" @click="go('base')">前往据点补给</button>
      </div>

      <div class="gx-panel">
        <div class="gx-panel-title">关键消耗品 <span class="gx-sub">带得越多，越要懂得节省</span></div>
        <div class="supply-grid">
          <article v-for="item in supplies" :key="item.name" class="supply-card">
            <div class="supply-top"><span>{{ item.code }}</span><b>{{ item.type }}</b></div>
            <h3>{{ item.name }}</h3>
            <p>{{ item.desc }}</p>
            <small>{{ item.note }}</small>
          </article>
        </div>
      </div>

      <div class="gx-panel economy-panel">
        <div class="economy-rule"><span>01</span><div><b>委托奖励产出缓慢</b><p>诡币与物资不会无限增长，每一次补给都需要提前规划。</p></div></div>
        <div class="economy-rule"><span>02</span><div><b>高危物资需要权限</b><p>强效压制与意识锚点等物资受到收容局权限约束，不能随意采购。</p></div></div>
        <div class="economy-rule"><span>03</span><div><b>消耗品不可替代</b><p>封印、屏蔽、压制与回溯分别解决不同阶段的问题，缺一不可。</p></div></div>
      </div>
    </section>

    <footer class="manual-footer">
      <span>驭诡局内部资料 · 调查员适读</span>
      <span>规则会更新，生存本能应保持警惕。</span>
    </footer>
  </div>
</template>

<script setup>
import SectNav from './SectNav.vue'

defineProps({ username: { type: String, required: true } })
const emit = defineEmits(['nav', 'logout'])

const chapters = [
  { id: 'erosion', short: '侵蚀与平衡' },
  { id: 'relics', short: '诡物系统' },
  { id: 'archives', short: '档案线索' },
  { id: 'supplies', short: '物资资源' }
]

const acquisitionRoutes = [
  { code: 'A-01', title: '鬼域拾取', desc: '在鬼域中发现并拾取已被封印的诡器。', risk: '风险：未知封印可能已经失效' },
  { code: 'A-02', title: '破译制衡', desc: '完整破译规则后，在短暂窗口期内完成制衡并驾驭。', risk: '风险：错过窗口期将遭反噬' },
  { code: 'A-03', title: '积分兑换', desc: '使用卷宗积分兑换官方登记在册的收容物。', risk: '风险：权限与库存受限' },
  { code: 'A-04', title: '旧收容点', desc: '探索废弃旧收容点，回收未被登记的遗留诡物。', risk: '风险：污染与未知禁忌' },
  { code: 'A-05', title: '诡异交易', desc: '与有意识的诡异进行危险交易，获得力量或线索。', risk: '风险：代价通常超出预期' }
]

const supplies = [
  { code: 'SUP-01', name: '封印胶带', type: '封印类', desc: '临时封印低阶诡物、异常物品或已触发的规则载体。', note: '一次性消耗 · 无法永久收容高危诡物' },
  { code: 'SUP-02', name: '信号屏蔽器', type: '防护类', desc: '屏蔽诡异声波与感应指引，降低被追踪、诱导的概率。', note: '副本必备 · 使用范围与时长有限' },
  { code: 'SUP-03', name: '压制药剂', type: '医疗类', desc: '短暂压低侵蚀进度，恢复一定的精神稳定。', note: '不能根除侵蚀 · 强效版本需要权限' },
  { code: 'SUP-04', name: '意识锚点', type: '保命类', desc: '稳定自我认知，是侵蚀濒临失控时唯一的回溯保命手段。', note: '数量稀少 · 高危权限物资' }
]

function go(key) { emit('nav', key) }
function scrollTo(id) { document.getElementById(id)?.scrollIntoView({ behavior: 'smooth', block: 'start' }) }
</script>

<style scoped>
.settings-page { background: linear-gradient(180deg, #141719 0%, #101214 100%); min-height: calc(100vh - 48px); }
.manual-code { font-size: 10px; letter-spacing: 2px; color: var(--text-dim); border: 1px solid var(--border); padding: 4px 8px; }
.manual-intro { display: grid; grid-template-columns: 1.4fr 1fr; gap: 28px; align-items: center; margin-top: 16px; padding: 24px; }
.eyebrow { font-size: 10px; letter-spacing: 3px; color: var(--blood-soft); }
.manual-intro h2 { margin-top: 9px; font-size: 21px; font-weight: 500; letter-spacing: 2px; color: var(--text); }
.manual-intro p { margin-top: 10px; color: var(--text-soft); font-size: 12px; line-height: 1.9; }
.intro-index { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; }
.intro-index button { display: flex; align-items: center; gap: 10px; padding: 10px; border: 1px solid var(--border); border-radius: 2px; background: transparent; color: var(--text-soft); font-family: inherit; font-size: 11px; cursor: pointer; transition: border-color .25s, background .25s; }
.intro-index button:hover { border-color: var(--primary); background: rgba(255,255,255,.035); }
.intro-index span { color: var(--blood-soft); font-size: 10px; letter-spacing: 1px; }
.manual-section { scroll-margin-top: 16px; margin-top: 30px; }
.section-heading { display: flex; align-items: center; gap: 14px; margin-bottom: 13px; }
.section-no { font-size: 24px; font-weight: 300; color: var(--blood-soft); letter-spacing: 1px; }
.section-heading h2 { font-size: 16px; font-weight: 600; letter-spacing: 2px; color: var(--text); }
.section-heading p { margin-top: 3px; font-size: 11px; color: var(--text-dim); }
.section-link { margin-left: auto; }
.rule-list { list-style: none; display: flex; flex-direction: column; }
.rule-list li { display: grid; grid-template-columns: 78px 1fr; gap: 12px; padding: 10px 0; border-bottom: 1px solid var(--border); font-size: 12px; line-height: 1.7; }
.rule-list li:last-child { border-bottom: none; }
.rule-list b { color: var(--text); font-weight: 500; }
.rule-list span { color: var(--text-soft); }
.rule-list.compact li { grid-template-columns: 92px 1fr; }
.danger-note { margin-top: 14px; padding: 10px 12px; border-left: 2px solid var(--blood); background: rgba(143,53,64,.08); color: var(--blood-soft); font-size: 11px; line-height: 1.7; }
.balance-flow { display: flex; align-items: stretch; gap: 8px; margin-bottom: 12px; }
.balance-flow > div { flex: 1; display: flex; flex-direction: column; gap: 6px; padding: 12px 9px; border: 1px solid var(--border); background: rgba(255,255,255,.02); }
.balance-flow span { font-size: 11px; color: var(--text-dim); }
.balance-flow b { font-size: 11px; line-height: 1.6; color: var(--text-soft); font-weight: 500; }
.balance-flow i { align-self: center; color: var(--text-dim); font-style: normal; }
.balance-flow .flow-danger { border-color: rgba(143,53,64,.45); }
.balance-flow .flow-danger b { color: var(--blood-soft); }
.route-grid { display: grid; grid-template-columns: repeat(5, 1fr); gap: 10px; }
.route-card { position: relative; min-height: 150px; padding: 14px 12px; border: 1px solid var(--border); background: rgba(255,255,255,.018); }
.route-index { font-size: 10px; color: var(--blood-soft); letter-spacing: 1px; }
.route-card h3 { margin-top: 13px; font-size: 13px; font-weight: 500; color: var(--text); }
.route-card p { margin-top: 8px; font-size: 11px; line-height: 1.7; color: var(--text-soft); }
.route-card small { display: block; margin-top: 12px; font-size: 10px; line-height: 1.6; color: var(--text-dim); }
.state-compare { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
.state-compare > div { padding: 14px; border: 1px solid var(--border); }
.compare-mark { display: block; width: 18px; height: 18px; border: 1px solid var(--border-strong); margin-bottom: 12px; }
.compare-mark.warehouse { background: rgba(91,132,150,.12); border-color: var(--cool); }
.compare-mark.active { background: rgba(143,53,64,.12); border-color: var(--blood); }
.state-compare h3 { font-size: 13px; font-weight: 500; color: var(--text); }
.state-compare p { margin-top: 7px; font-size: 11px; line-height: 1.7; color: var(--text-soft); }
.attribute-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 9px; }
.attribute-grid > div { display: flex; flex-direction: column; gap: 5px; padding: 11px; border: 1px solid var(--border); }
.attribute-grid span { font-size: 10px; color: var(--text-dim); letter-spacing: 1px; }
.attribute-grid b { font-size: 11px; line-height: 1.6; color: var(--text-soft); font-weight: 500; }
.source-card > p { font-size: 12px; line-height: 1.85; color: var(--text-soft); }
.source-card.official { border-top: 2px solid var(--cool); }
.source-card.personal { border-top: 2px solid var(--risk-c); }
.source-warning { margin-top: 13px; padding: 9px 11px; background: rgba(143,53,64,.07); border-left: 2px solid var(--blood); color: var(--blood-soft); font-size: 11px; line-height: 1.7; }
.verify-panel { display: flex; align-items: center; gap: 16px; }
.verify-label { flex-shrink: 0; padding: 4px 9px; border: 1px solid var(--border-strong); color: var(--text-soft); font-size: 11px; letter-spacing: 1px; }
.verify-panel p { color: var(--text-soft); font-size: 12px; line-height: 1.8; }
.supply-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 10px; }
.supply-card { padding: 15px 13px; border: 1px solid var(--border); background: rgba(255,255,255,.018); }
.supply-top { display: flex; justify-content: space-between; gap: 8px; font-size: 10px; color: var(--text-dim); }
.supply-top b { color: var(--cool-soft); font-weight: 400; }
.supply-card h3 { margin-top: 15px; font-size: 14px; font-weight: 500; color: var(--text); }
.supply-card p { margin-top: 8px; min-height: 58px; font-size: 11px; line-height: 1.7; color: var(--text-soft); }
.supply-card small { display: block; margin-top: 12px; padding-top: 9px; border-top: 1px solid var(--border); font-size: 10px; line-height: 1.6; color: var(--text-dim); }
.economy-panel { display: grid; grid-template-columns: repeat(3, 1fr); gap: 18px; }
.economy-rule { display: flex; gap: 11px; }
.economy-rule > span { color: var(--blood-soft); font-size: 11px; }
.economy-rule b { font-size: 12px; font-weight: 500; color: var(--text); }
.economy-rule p { margin-top: 6px; font-size: 11px; line-height: 1.7; color: var(--text-dim); }
.manual-footer { display: flex; justify-content: space-between; gap: 16px; margin-top: 34px; padding-top: 14px; border-top: 1px solid var(--border); color: var(--text-dim); font-size: 10px; letter-spacing: .5px; }
@media (max-width: 1020px) {
  .route-grid { grid-template-columns: repeat(3, 1fr); }
  .supply-grid { grid-template-columns: repeat(2, 1fr); }
}
@media (max-width: 780px) {
  .manual-intro { grid-template-columns: 1fr; }
  .route-grid, .supply-grid, .economy-panel { grid-template-columns: 1fr; }
  .balance-flow { flex-direction: column; }
  .balance-flow i { transform: rotate(90deg); }
  .section-heading { flex-wrap: wrap; }
  .section-link { margin-left: 0; }
  .manual-footer { flex-direction: column; }
}
</style>
