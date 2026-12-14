<template>
  <div class="gx-page state-page">
    <SectNav active="status" :username="username" @nav="k => emit('nav', k)" @logout="emit('logout')" />

    <header class="gx-hero">
      <div>
        <h1>状态</h1>
        <p>侵蚀正在悄然发生 —— 时刻留意身体与意识</p>
      </div>
      <div class="gx-hero-actions">
        <button type="button" class="settings-btn" @click="openSettings">设置</button>
      </div>
    </header>

    <!-- 侵蚀进度环：中心，环体随侵蚀由灰转暗红 -->
    <section class="erosion-center">
      <div class="erosion-ring" :style="ringStyle">
        <div class="erosion-num">
          <b>{{ status.erosion ?? 0 }}</b><span>%</span>
        </div>
      </div>
      <div class="erosion-info">
        <span class="erosion-caption">当前侵蚀进度</span>
        <p class="erosion-state" :class="'state-' + status.bodyState">{{ status.bodyState || '清醒' }}</p>
        <span class="erosion-note">侵蚀不可逆，只能被压制</span>
      </div>
    </section>

    <section class="erosion-rules">
      <div><span>侵蚀来源</span><b>鬼域 · 诡物 · 灵异力量</b></div>
      <div><span>压制方式</span><b>药剂 / 休整 · 70% 后休息无效</b></div>
      <div><span>保命手段</span><b>意识锚点 · 唯一回溯</b></div>
      <div class="ghost-rule"><span>满值结局</span><b>100% 直接鬼化 · 本局终结</b></div>
    </section>
    <p v-if="(status.erosion ?? 0) >= 90" class="critical-warning">鬼化临界：立即停止动用灵异力量，保留意识锚点，等待回溯或撤离窗口。</p>

    <!-- 信息栏：对齐排列 -->
    <section class="info-list">
      <div class="info-row"><span class="info-label">当前身体状态</span><b>{{ status.bodyState || '清醒' }}</b></div>
      <div class="info-row"><span class="info-label">驾驭诡物数量</span><b>{{ data.activeRelics ?? 0 }}</b></div>
      <div class="info-row"><span class="info-label">意识锚点剩余</span><b><i class="diamond"></i>{{ status.anchors ?? 0 }}</b></div>
      <div class="info-row"><span class="info-label">诡币余额</span><b>{{ status.coins ?? 0 }}</b></div>
      <div class="info-row"><span class="info-label">灵异平衡</span><b>{{ balance.state || '稳定' }} <small class="info-sub">+{{ balance.growthPerTurn || 0 }}%/回合</small></b></div>
      <div class="info-row"><span class="info-label">全域污染等级</span><b :class="{ 'pollution-high': (status.worldLevel || 1) > 1 }">Lv.{{ status.worldLevel || 1 }}</b></div>
    </section>

    <div class="gx-cols">
      <!-- 左列：行动统计 + 历程 -->
      <div>
        <section class="gx-panel">
          <div class="gx-panel-title">本次行动统计</div>
          <div class="stat-list">
            <div class="stat-row"><span>行动次数</span><b>{{ data.actionStat?.actionCount ?? 0 }}</b></div>
            <div class="stat-row"><span>鬼化危机</span><b>{{ data.actionStat?.crisisCount ?? 0 }}</b></div>
            <div class="stat-row"><span>历程记录</span><b>{{ data.actionStat?.journeyCount ?? 0 }}</b></div>
          </div>
        </section>

        <section class="gx-panel">
          <div class="gx-panel-title">个人历程</div>
          <p v-if="!data.journey?.length" class="gx-empty">暂无历程记录</p>
          <ul v-else class="record-list left-records">
            <li v-for="r in data.journey" :key="r.id" class="record-row">
              <span class="record-bar"></span>
              <div><strong>{{ r.title }}</strong><span>{{ fmtTime(r.createTime) }}</span></div>
            </li>
          </ul>
        </section>

        <section class="gx-panel">
          <div class="gx-panel-title crisis-title">过往鬼化危机记录</div>
          <p v-if="!data.crises?.length" class="gx-empty">暂无鬼化危机 —— 保持警惕</p>
          <ul v-else class="record-list left-records">
            <li v-for="r in data.crises" :key="r.id" class="record-row crisis">
              <span class="record-bar"></span>
              <div><strong>{{ r.title }}</strong><span>{{ r.detail }}</span><span>{{ fmtTime(r.createTime) }}</span></div>
            </li>
          </ul>
        </section>
      </div>

      <!-- 右列：个人备注 + 最近行动 -->
      <div>
        <section class="gx-panel">
          <div class="gx-panel-title">个人备注</div>
          <textarea v-model="note" class="gx-textarea gx-handwriting" placeholder="写下你想记住的事 —— 规则、教训、或者某个名字…"></textarea>
          <div style="text-align:right;margin-top:10px">
            <button type="button" class="gx-btn gx-btn-sm" :disabled="savingNote" @click="saveNote">{{ savingNote ? '保存中…' : '保存备注' }}</button>
          </div>
        </section>

        <section class="gx-panel">
          <div class="gx-panel-title">最近行动</div>
          <p v-if="!data.actions?.length" class="gx-empty">暂无行动记录</p>
          <ul v-else class="record-list">
            <li v-for="r in data.actions" :key="r.id" class="record-row">
              <span class="record-bar"></span>
              <div><strong>{{ r.title }}</strong><span>{{ r.detail }}</span><span>{{ fmtTime(r.createTime) }}</span></div>
            </li>
          </ul>
        </section>
      </div>
    </div>

    <!-- 设置弹层 -->
    <div v-if="showSettings" class="gx-overlay" @click.self="showSettings = false">
      <div class="gx-modal">
        <button class="gx-modal-close" @click="showSettings = false">×</button>
        <h3>终端设置</h3>
        <div class="setting-row">
          <div><b>音效</b><span>界面交互提示音</span></div>
          <button type="button" class="toggle" :class="{ on: settings.sound === 1 }" @click="settings.sound = settings.sound === 1 ? 0 : 1"><span></span></button>
        </div>
        <div class="setting-row">
          <div><b>高侵蚀视觉失真</b><span>侵蚀进入危险区间时启用轻微画面干扰</span></div>
          <button type="button" class="toggle" :class="{ on: settings.distortion === 1 }" @click="settings.distortion = settings.distortion === 1 ? 0 : 1"><span></span></button>
        </div>
        <div class="gx-modal-actions">
          <button type="button" class="gx-btn" @click="showSettings = false">取消</button>
          <button type="button" class="gx-btn gx-btn-primary" :disabled="savingSettings" @click="saveSettings">{{ savingSettings ? '保存中…' : '保存设置' }}</button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed, inject, onMounted, reactive, ref } from 'vue'
import SectNav from './SectNav.vue'
import { useToast } from '../composables/useToast'
import { gxStatus, gxUpdateNote, gxUpdateSettings, gxRelics } from '../api/gx'

const props = defineProps({ username: { type: String, required: true } })
const emit = defineEmits(['nav', 'logout'])
const { showToast } = useToast()
const syncErosion = inject('syncErosion', () => {})

const data = ref({ status: {}, activeRelics: 0, journey: [], actions: [], crises: [], actionStat: {} })
const status = computed(() => data.value.status || {})
const balance = ref({})
const note = ref('')
const savingNote = ref(false)
const showSettings = ref(false)
const savingSettings = ref(false)
const settings = reactive({ sound: 1, distortion: 1 })

function erosionLevel(v) { return v >= 70 ? 'high' : v >= 45 ? 'mid' : 'low' }

// 环体随侵蚀由低饱和冷灰逐步转暗红，无辉光
const ringStyle = computed(() => {
  const v = Math.max(0, Math.min(100, status.value.erosion || 0))
  const color = v >= 70 ? '#7d2b35' : v >= 45 ? '#9d4a4f' : v >= 25 ? '#8a6b54' : '#6c757b'
  return { background: `conic-gradient(${color} ${v * 3.6}deg, rgba(255,255,255,.05) 0deg)` }
})

function fmtTime(t) { return t ? String(t).replace('T', ' ').slice(0, 16) : '' }

async function load() {
  try {
    data.value = await gxStatus(props.username, 20)
    try { balance.value = (await gxRelics(props.username)).balance || {} } catch { balance.value = {} }
    note.value = status.value.note || ''
    settings.sound = status.value.sound ?? 1
    settings.distortion = status.value.distortion ?? 1
    syncErosion(erosionLevel(status.value.erosion || 0), settings.distortion === 1)
  } catch (e) { showToast(e.message) }
}
async function saveNote() {
  savingNote.value = true
  try {
    await gxUpdateNote(props.username, note.value)
    showToast('个人备注已保存')
    await load()
  } catch (e) { showToast(e.message) } finally { savingNote.value = false }
}
async function saveSettings() {
  savingSettings.value = true
  try {
    await gxUpdateSettings(props.username, settings.sound, settings.distortion)
    syncErosion(erosionLevel(status.value.erosion || 0), settings.distortion === 1)
    showToast('设置已保存')
    showSettings.value = false
  } catch (e) { showToast(e.message) } finally { savingSettings.value = false }
}
function openSettings() { showSettings.value = true }

onMounted(load)
</script>

<style scoped>
.state-page { background: var(--bg); min-height: calc(100vh - 48px); }

/* 中心：进度环 + 留白 */
.erosion-center {
  display: flex; align-items: center; justify-content: center; gap: 44px;
  padding: 46px 20px 40px;
}
.erosion-ring {
  width: 138px; height: 138px; border-radius: 50%;
  display: grid; place-items: center; flex-shrink: 0;
  transition: background .6s ease;
}
.erosion-num {
  width: 116px; height: 116px; border-radius: 50%;
  background: #191c1f; display: flex; align-items: center; justify-content: center;
}
.erosion-num b { font-size: 40px; color: var(--text); line-height: 1; font-weight: 300; }
.erosion-num span { font-size: 15px; color: var(--text-dim); margin-left: 2px; }
.erosion-info { display: flex; flex-direction: column; gap: 8px; }
.erosion-caption { font-size: 11px; letter-spacing: 2px; color: var(--text-dim); }
.erosion-state { font-size: 18px; letter-spacing: 3px; color: var(--text); }
.state-清醒, .state-轻度侵蚀 { color: var(--text-soft); }
.state-中度侵蚀 { color: var(--risk-c); }
.state-深度侵蚀, .state-鬼化临界 { color: var(--blood-soft); }
.state-严重鬼化 { color: #b25c66; }
.erosion-note { font-size: 11px; color: var(--text-dim); }
.erosion-rules { display: grid; grid-template-columns: repeat(4, 1fr); gap: 8px; max-width: 940px; margin: 0 auto 18px; }
.erosion-rules > div { display: flex; flex-direction: column; gap: 6px; padding: 11px 12px; border: 1px solid var(--border); background: rgba(255,255,255,.018); }
.erosion-rules span { color: var(--text-dim); font-size: 10px; letter-spacing: 1px; }
.erosion-rules b { color: var(--text-soft); font-size: 11px; line-height: 1.6; font-weight: 500; }
.erosion-rules .ghost-rule { border-color: rgba(143,53,64,.45); }
.erosion-rules .ghost-rule b { color: var(--blood-soft); }
.critical-warning { max-width: 940px; margin: 0 auto 18px; padding: 10px 13px; border-left: 2px solid var(--blood); background: rgba(143,53,64,.08); color: var(--blood-soft); font-size: 11px; line-height: 1.7; }
@media (max-width: 780px) { .erosion-rules { grid-template-columns: 1fr 1fr; } }

/* 信息栏：对齐 */
.info-list { max-width: 520px; margin: 0 auto 30px; border-top: 1px solid var(--border); }
.info-row { display: flex; justify-content: space-between; align-items: center; padding: 11px 6px; border-bottom: 1px solid var(--border); }
.info-label { font-size: 12px; color: var(--text-dim); }
.info-row b { font-size: 13px; color: var(--text); font-weight: 500; display: inline-flex; align-items: center; gap: 8px; }
.diamond { display: inline-block; width: 8px; height: 8px; border: 1px solid var(--cool); transform: rotate(45deg); }
.info-sub { font-size: 10px; color: var(--text-dim); font-weight: 400; }
.pollution-high { color: var(--blood-soft); }

/* 统计：文字对齐 */
.stat-list { display: flex; flex-direction: column; }
.stat-row { display: flex; justify-content: space-between; padding: 9px 2px; border-bottom: 1px solid var(--border); font-size: 12px; }
.stat-row:last-child { border-bottom: none; }
.stat-row span { color: var(--text-dim); }
.stat-row b { color: var(--text); font-weight: 500; }

/* 记录：靠左 */
.record-list { list-style: none; display: flex; flex-direction: column; }
.record-row { display: flex; gap: 12px; padding: 9px 2px; border-bottom: 1px solid var(--border); }
.record-row:last-child { border-bottom: none; }
.record-bar { width: 2px; align-self: stretch; background: var(--primary); flex-shrink: 0; }
.record-row.crisis .record-bar { background: var(--blood); }
.record-row div { display: flex; flex-direction: column; gap: 3px; }
.record-row strong { color: var(--text); font-size: 12px; font-weight: 500; }
.record-row span { color: var(--text-dim); font-size: 11px; }
.crisis-title { color: var(--blood-soft); }
.crisis-title::before { background: var(--blood); }

/* 设置按钮：小而低调 */
.settings-btn {
  padding: 4px 11px; border: 1px solid var(--border); border-radius: 2px;
  background: transparent; color: var(--text-dim); font-family: inherit;
  font-size: 11px; letter-spacing: 1px; cursor: pointer; transition: color .25s ease, border-color .25s ease;
}
.settings-btn:hover { color: var(--text-soft); border-color: var(--primary); }

/* 设置开关 */
.setting-row { display: flex; align-items: center; justify-content: space-between; padding: 14px 0; border-bottom: 1px solid var(--border); }
.setting-row div { display: flex; flex-direction: column; gap: 4px; }
.setting-row b { color: var(--text); font-size: 13px; font-weight: 500; }
.setting-row span { color: var(--text-dim); font-size: 11px; }
.toggle { width: 40px; height: 22px; border-radius: 2px; border: 1px solid var(--border-strong); background: rgba(255,255,255,.04); cursor: pointer; position: relative; transition: background .25s ease; }
.toggle span { position: absolute; top: 2px; left: 2px; width: 16px; height: 16px; background: var(--text-dim); transition: transform .25s ease, background .25s ease; }
.toggle.on { background: rgba(124,138,146,.3); }
.toggle.on span { transform: translateX(18px); background: var(--text); }
</style>
