<template>
  <div class="gx-page base-page">
    <SectNav active="base" :username="username" @nav="k => emit('nav', k)" @logout="emit('logout')" />

    <header class="gx-hero">
      <div>
        <h1>据点</h1>
        <p>后勤控制台 —— 采购物资、布置防线、短暂休息</p>
      </div>
      <div class="gx-hero-actions">
        <span class="coin-pill">诡币 <b>{{ data.coins ?? 0 }}</b></span>
      </div>
    </header>

    <div class="gx-cols">
      <!-- 左列：物资商店 + 仓库 -->
      <div>
        <section class="gx-panel">
          <div class="gx-panel-title">物资商店 <span class="gx-sub">压制 / 封印 / 锚点耗材</span></div>
          <div class="shop-list">
            <div v-for="s in data.supplies" :key="s.id" class="shop-item">
              <span class="line-icon" aria-hidden="true"></span>
              <div class="shop-info">
                <h4>{{ s.name }}</h4>
                <p>{{ s.effect }}</p>
              </div>
              <div class="shop-buy">
                <span class="shop-price">{{ s.price }}</span>
                <input v-model.number="qtyMap[s.id]" type="number" min="1" max="99" class="qty-input">
                <button type="button" class="gx-btn gx-btn-sm" :disabled="busy" @click="buy(s)">购入</button>
              </div>
            </div>
          </div>
        </section>

        <section class="gx-panel">
          <div class="gx-panel-title">仓库清单</div>
          <p v-if="!data.inventory?.length" class="gx-empty">仓库空空如也，去商店采购吧</p>
          <table v-else class="inv-table">
            <thead><tr><th>物资</th><th>类别</th><th class="num">数量</th><th class="num">操作</th></tr></thead>
            <tbody>
              <tr v-for="inv in data.inventory" :key="inv.id">
                <td>{{ inv.name }}</td>
                <td class="cat">{{ inv.category }}</td>
                <td class="num">×{{ inv.quantity }}</td>
                <td class="num">
                  <button
                    v-if="inv.category === '压制药剂' || inv.category === '意识锚点耗材'"
                    type="button" class="gx-btn gx-btn-sm"
                    :disabled="busy || inv.quantity <= 0" @click="use(inv)"
                  >使用</button>
                  <span v-else class="dash">—</span>
                </td>
              </tr>
            </tbody>
          </table>
        </section>
      </div>

      <!-- 右列：据点布置平面图 + 休息 -->
      <div>
        <section class="gx-panel">
          <div class="gx-panel-title">据点布置</div>
          <!-- 简易平面图 -->
          <div class="floorplan">
            <div class="fp-grid">
              <div v-for="(f, i) in data.facilities" :key="f.id" class="fp-cell" :class="{ 'node-on': f.installed === 1, 'node-hot': isHot(f) }">
                <span class="fp-node"></span>
                <span class="fp-label">{{ f.name }}</span>
              </div>
              <div class="fp-cell fp-self"><span class="fp-self-mark"></span><span class="fp-label">据点</span></div>
            </div>
            <div class="fp-legend"><span><i class="lg cool"></i>已启用</span><span><i class="lg off"></i>未启用</span><span><i class="lg hot"></i>污染偏高</span></div>
          </div>

          <div class="pollution-head">
            <span>据点污染风险</span>
            <b :class="pollutionClass">{{ riskLabel }} · {{ data.pollutionRisk || 0 }}%</b>
          </div>
          <div class="pollution-bar"><div class="pollution-fill" :style="{ width: (data.pollutionRisk || 0) + '%' }"></div></div>

          <ul class="facility-list">
            <li v-for="f in data.facilities" :key="f.id" class="facility-row">
              <div class="facility-info">
                <strong>{{ f.name }}</strong>
                <span>污染 -{{ f.reduceValue }}% · {{ f.effect }}</span>
              </div>
              <button type="button" class="gx-btn gx-btn-sm" :class="{ 'gx-btn-primary': f.installed === 1 }" :disabled="busy" @click="toggleFacility(f)">
                {{ f.installed === 1 ? '已安装' : '安装' }}
              </button>
            </li>
          </ul>
        </section>

        <section class="gx-panel rest-panel">
          <div class="gx-panel-title">据点休息</div>
          <p class="rest-desc">短暂压制侵蚀进度，让精神恢复清明。鬼化无法根除 —— 侵蚀只会暂缓，不会消失。</p>
          <button type="button" class="rest-btn" :disabled="busy" @click="doRest">休息 · 侵蚀 -6%</button>
        </section>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed, onMounted, reactive, ref } from 'vue'
import SectNav from './SectNav.vue'
import { useToast } from '../composables/useToast'
import { gxBase, gxBuySupply, gxToggleFacility, gxRest, gxUseSupply } from '../api/gx'

const props = defineProps({ username: { type: String, required: true } })
const emit = defineEmits(['nav', 'logout'])
const { showToast } = useToast()

const data = ref({ supplies: [], inventory: [], facilities: [], pollutionRisk: 0, coins: 0 })
const qtyMap = reactive({})
const busy = ref(false)

const riskLabel = computed(() => {
  const v = data.value.pollutionRisk || 0
  if (v >= 40) return '高'
  if (v >= 25) return '中'
  if (v >= 10) return '低'
  return '极低'
})
const pollutionClass = computed(() => ({
  高: 'pol-high', 中: 'pol-mid', 低: 'pol-low', 极低: 'pol-min'
}[riskLabel.value]))

// 平面图光点：已安装设施在污染偏高时转红
function isHot(f) { return f.installed === 1 && (data.value.pollutionRisk || 0) >= 40 }

async function load() {
  try {
    data.value = await gxBase(props.username)
    for (const s of data.value.supplies || []) {
      if (!qtyMap[s.id]) qtyMap[s.id] = 1
    }
  } catch (e) { showToast(e.message) }
}
async function buy(s) {
  const qty = qtyMap[s.id] || 1
  busy.value = true
  try {
    const res = await gxBuySupply(props.username, s.id, qty)
    showToast(`已购入「${s.name}」×${qty}，花费 ${res.cost} 诡币`)
    await load()
  } catch (e) { showToast(e.message) } finally { busy.value = false }
}
async function use(inv) {
  busy.value = true
  try {
    const res = await gxUseSupply(props.username, inv.id)
    showToast(res.msg || '已使用')
    await load()
  } catch (e) { showToast(e.message) } finally { busy.value = false }
}
async function toggleFacility(f) {
  busy.value = true
  try {
    const res = await gxToggleFacility(props.username, f.id)
    showToast(res.installed === 1 ? `已安装「${f.name}」` : `已拆除「${f.name}」`)
    await load()
  } catch (e) { showToast(e.message) } finally { busy.value = false }
}
async function doRest() {
  busy.value = true
  try {
    const res = await gxRest(props.username)
    showToast(`休息完成，侵蚀降至 ${res.erosion}% · 鬼化无法根除`)
    await load()
  } catch (e) { showToast(e.message) } finally { busy.value = false }
}

onMounted(load)
</script>

<style scoped>
.base-page { background: linear-gradient(180deg, #181b1e 0%, #15181b 100%); min-height: calc(100vh - 48px); }

.coin-pill { padding: 5px 12px; border: 1px solid var(--border); border-radius: 2px; font-size: 12px; color: var(--text-dim); }
.coin-pill b { color: var(--text); font-weight: 600; margin-left: 4px; }

/* 商店：一行一条 */
.shop-list { display: flex; flex-direction: column; }
.shop-item {
  display: flex; align-items: center; gap: 12px;
  padding: 11px 4px; border-bottom: 1px solid var(--border);
}
.shop-item:last-child { border-bottom: none; }
.line-icon {
  width: 22px; height: 22px; flex-shrink: 0; position: relative;
  border: 1px solid var(--border-strong); border-radius: 2px;
}
.line-icon::before, .line-icon::after { content: ""; position: absolute; background: var(--primary); }
.line-icon::before { left: 5px; right: 5px; top: 10px; height: 1px; }
.line-icon::after { top: 5px; bottom: 5px; left: 10px; width: 1px; }
.shop-info { flex: 1; min-width: 0; }
.shop-info h4 { font-size: 12px; color: var(--text); font-weight: 600; }
.shop-info p { font-size: 11px; color: var(--text-dim); margin-top: 3px; }
.shop-buy { display: flex; align-items: center; gap: 7px; }
.shop-price { color: var(--text-soft); font-size: 12px; min-width: 34px; text-align: right; }
.shop-price::after { content: " 币"; color: var(--text-dim); font-size: 10px; }
.qty-input { width: 42px; padding: 4px 5px; border: 1px solid var(--border); border-radius: 2px; background: var(--card-input); color: var(--text); font-family: inherit; font-size: 12px; text-align: center; }

/* 仓库表格 */
.inv-table { width: 100%; border-collapse: collapse; font-size: 12px; }
.inv-table th { text-align: left; padding: 8px 6px; color: var(--text-dim); font-weight: 400; font-size: 11px; border-bottom: 1px solid var(--border-strong); }
.inv-table td { padding: 9px 6px; color: var(--text-soft); border-bottom: 1px solid var(--border); }
.inv-table tr:last-child td { border-bottom: none; }
.inv-table .cat { color: var(--text-dim); }
.inv-table .num { text-align: right; }
.inv-table .dash { color: var(--text-dim); }

/* 据点简易平面图 */
.floorplan { padding: 14px; border: 1px solid var(--border); border-radius: 2px; background: rgba(0,0,0,.16); margin-bottom: 16px; }
.fp-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 8px; }
.fp-cell {
  position: relative; min-height: 60px; display: flex; flex-direction: column;
  align-items: center; justify-content: center; gap: 7px;
  border: 1px dashed var(--border); border-radius: 2px;
}
.fp-node { width: 9px; height: 9px; border-radius: 50%; background: #3b4146; border: 1px solid var(--border-strong); transition: background .4s ease, box-shadow .4s ease; }
.fp-cell.node-on .fp-node { background: var(--cool); box-shadow: 0 0 8px rgba(91,132,150,.8); border-color: var(--cool-soft); }
.fp-cell.node-hot .fp-node { background: var(--blood); box-shadow: 0 0 8px rgba(143,53,64,.85); border-color: var(--blood-soft); }
.fp-label { font-size: 10px; color: var(--text-dim); }
.fp-self-mark { width: 12px; height: 12px; border: 1px solid var(--primary); transform: rotate(45deg); }
.fp-legend { display: flex; gap: 16px; margin-top: 12px; font-size: 10px; color: var(--text-dim); flex-wrap: wrap; }
.fp-legend span { display: inline-flex; align-items: center; gap: 5px; }
.lg { width: 7px; height: 7px; border-radius: 50%; display: inline-block; }
.lg.cool { background: var(--cool); }
.lg.off { background: #3b4146; }
.lg.hot { background: var(--blood); }

.pollution-head { display: flex; justify-content: space-between; font-size: 12px; color: var(--text-soft); margin-bottom: 8px; }
.pollution-head b { font-size: 12px; font-weight: 600; }
.pol-high { color: #b25c66; }
.pol-mid { color: var(--risk-b); }
.pol-low { color: var(--risk-c); }
.pol-min { color: var(--success); }
.pollution-bar { height: 4px; background: rgba(255,255,255,.05); border-radius: 2px; overflow: hidden; margin-bottom: 14px; }
.pollution-fill { height: 100%; background: var(--primary); transition: width .4s ease; }

.facility-list { list-style: none; display: flex; flex-direction: column; }
.facility-row { display: flex; align-items: center; gap: 12px; padding: 9px 2px; border-bottom: 1px solid var(--border); }
.facility-row:last-child { border-bottom: none; }
.facility-info { flex: 1; display: flex; flex-direction: column; gap: 3px; }
.facility-info strong { color: var(--text); font-size: 12px; font-weight: 500; }
.facility-info span { color: var(--text-dim); font-size: 11px; }

/* 休息按钮：低调冷蓝 */
.rest-panel { background: rgba(91,132,150,.05); }
.rest-desc { color: var(--text-soft); font-size: 12px; line-height: 1.7; margin-bottom: 14px; }
.rest-btn {
  width: 100%; padding: 9px; border: 1px solid rgba(91,132,150,.55); border-radius: 2px;
  background: rgba(91,132,150,.12); color: var(--cool-soft);
  font-family: inherit; font-size: 12px; letter-spacing: 1px; cursor: pointer;
  transition: background .25s ease;
}
.rest-btn:hover:not(:disabled) { background: rgba(91,132,150,.22); }
.rest-btn:disabled { opacity: .4; cursor: not-allowed; }
</style>
