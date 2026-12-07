<template>
  <div class="page">
    <SectNav active="profile" :username="username" @nav="k => emit('nav', k)" @logout="emit('logout')" />

    <!-- 洞府之名 -->
    <header class="hero">
      <span class="hero-seal">吾</span>
      <div>
        <h1>洞府</h1>
        <p class="hero-desc">一洞一府一乾坤，道友的修行印记皆在此处</p>
      </div>
    </header>

    <p v-if="error" class="empty">{{ error }}</p>

    <template v-else>
      <!-- ===== 道友档案卡 ===== -->
      <section class="profile-card">
        <div class="avatar-big" :class="{ editing: editing }" @click="editing = !editing" title="点击修改档案">
          <img
            v-if="isImageUrl(profile.icon)"
            class="avatar-img"
            :src="profile.icon"
            :alt="profile.nickname || username"
          />
          <template v-else>{{ profile.icon || '🧙' }}</template>
        </div>

        <div class="profile-main">
          <div class="name-line">
            <h2>{{ profile.nickname || username }}</h2>
            <span class="realm-pill" :class="realmClass(profile.realm)">{{ myFullRealm }}</span>
            <span class="hall-tag">{{ profile.hall || '血煞堂' }}</span>
          </div>
          <p class="uname-line">道号 {{ username }} · 入宗 {{ fmtDate(user.createdAt) }}</p>
          <p class="bio">「{{ profile.bio || '此人懒于参道，尚未留下道语。' }}」</p>
        </div>

        <button class="edit-btn" type="button" @click="editing = !editing">
          {{ editing ? '收起' : '修改档案' }}
        </button>
      </section>

      <!-- ===== 修改档案表单 ===== -->
      <section v-if="editing" class="edit-panel">
        <div class="form-grid">
          <label class="field">
            <span>道号</span>
            <input v-model="form.nickname" maxlength="20" placeholder="展示用的道号" />
          </label>
          <label class="field field-wide">
            <span>头像（emoji 或图片链接 http/https）</span>
            <input v-model.trim="form.icon" maxlength="512" placeholder="🧙 或 https://... 的图片地址" />
          </label>
          <label class="field">
            <span>境界</span>
            <select v-model="form.realm">
              <option v-for="r in REALMS" :key="r" :value="r">{{ r }}</option>
            </select>
          </label>
          <label class="field">
            <span>堂口</span>
            <select v-model="form.hall">
              <option v-for="h in HALLS" :key="h" :value="h">{{ h }}</option>
            </select>
          </label>
          <label class="field field-wide">
            <span>道语（签名）</span>
            <input v-model="form.bio" maxlength="100" placeholder="留一句道语镇宅" />
          </label>
        </div>
        <div class="form-actions">
          <button class="btn-ghost" type="button" @click="cancelEdit">还 原</button>
          <button class="btn-primary" type="button" :disabled="saving" @click="submit">
            {{ saving ? '封存中…' : '封存档案' }}
          </button>
        </div>
      </section>

      <!-- ===== 修为进度条 ===== -->
      <section class="cultivation-bar">
        <div class="cb-head">
          <span class="cb-title">✨ 修为进度</span>
          <span class="cb-realm">{{ myFullRealm }}</span>
          <span class="cb-num">{{ fmtNum(stats.cultivation || 0) }} / {{ fmtNum(nextThreshold || 0) }}</span>
        </div>
        <div class="cb-track"><div class="cb-fill" :style="{ width: progressPercent + '%' }"></div></div>
        <p class="cb-hint">
          <template v-if="nextRealm">再积 <b>{{ fmtNum(Math.max(0, (nextThreshold || 0) - (stats.cultivation || 0))) }}</b> 点修为可晋 <b>{{ nextRealm }}</b> —— 去魔功殿苦修，或在洞府布聚灵阵抓灵石</template>
          <template v-else>已至修行尽头，魔尊之位非你莫属</template>
        </p>
      </section>

      <!-- ===== 修行统计（核心五项，明细见下方各页签） ===== -->
      <section class="stats-head">
        <h2>修行印记</h2>
        <span>一宗一脉，皆记于此</span>
      </section>
      <section class="stats-row">
        <div class="stat">
          <b>{{ stats.contributionAvailable ?? 0 }}<i class="stat-sub">累计 {{ stats.contributionTotal || 0 }} · 参悟 {{ stats.skillSpent || 0 }} · 破界 {{ stats.secretSpent || 0 }}</i></b>
          <span>可用贡献值</span>
          <small class="stat-dim">交差所得，扣除参悟、破界与血祭</small>
        </div>
        <div class="stat">
          <b>{{ stats.stonesAvailable ?? 0 }}<i class="stat-sub">累计 {{ stats.stonesTotal || 0 }} · 修炼耗 {{ stats.stonesSpent || 0 }}</i></b>
          <span>可用灵石</span>
          <small class="stat-dim">魔功血丹与坊市买卖通用</small>
        </div>
        <div class="stat">
          <b>{{ stats.cultivation || 0 }}<i class="stat-sub">修炼 {{ stats.cultivationPractice || 0 }} 次</i></b>
          <span>修为（{{ myFullRealm }}）</span>
          <small class="stat-link" @click="go('cultivation')">去魔功殿 →</small>
        </div>
        <div class="stat">
          <b>{{ stats.questDone || 0 }}<i v-if="stats.questActive" class="stat-sub">+{{ stats.questActive }} 进行中</i></b>
          <span>任务阁功勋</span>
          <small class="stat-link" @click="go('quest')">去接令 →</small>
        </div>
        <div class="stat">
          <b>{{ stats.postCount || 0 }}<i v-if="stats.likeCount" class="stat-sub">♡ {{ stats.likeCount }}</i></b>
          <span>血辩之帖</span>
          <small class="stat-link" @click="loadTab('posts')">看我的帖 →</small>
        </div>
        <div class="stat">
          <b>{{ stats.marketTradeCount || 0 }}<i class="stat-sub">买耗 {{ stats.marketSpent || 0 }} · 卖得 {{ stats.marketEarned || 0 }}</i></b>
          <span>坊市交易</span>
          <small class="stat-link" @click="go('market')">去坊市 →</small>
        </div>
      </section>

      <!-- ===== 洞府小游戏：聚灵阵 ===== -->
      <section class="game-wrap">
        <div class="section-head">
          <h2>🔮 聚灵阵</h2>
          <p class="section-sub">布阵三十息，抓取飘散灵石换修为 —— 避开血咒符，命中越多修为越厚</p>
        </div>

        <div class="game-meta">
          <span class="meta-item">历史最佳 <b>{{ gameState.bestScore || 0 }}</b> 分</span>
          <span class="meta-item">今日已布 <b>{{ gameState.playsToday || 0 }}</b> / {{ gameState.dailyLimit || 30 }} 阵</span>
          <span class="meta-item">本局封顶 <b>+{{ gameState.maxGain || 220 }}</b> 修为</span>
        </div>

        <div class="game-board" :class="{ playing: gamePlaying }">
          <!-- 待机态 -->
          <template v-if="!gamePlaying && !gameResult">
            <div class="game-idle">
              <span class="idle-sigil">聚</span>
              <h3>灵气将起，道友可准备好了？</h3>
              <p>三十息内点中<b>灵石</b>得分，点中<b>血咒符</b>倒扣 —— 手快者得修为</p>
              <button
                type="button"
                class="game-start"
                :disabled="gameRemain > 0 || (gameState.remainingToday ?? 30) <= 0"
                @click="startGame"
              >
                {{ gameRemain > 0 ? `调息中 ${gameRemain}s` : ((gameState.remainingToday ?? 30) <= 0 ? '今日阵满' : '布 阵') }}
              </button>
            </div>
          </template>

          <!-- 进行中 -->
          <template v-else-if="gamePlaying">
            <div class="game-hud">
              <span class="hud-time">⏱ {{ gameTimeLeft }}s</span>
              <span class="hud-score">得分 <b>{{ gameScore }}</b></span>
              <span class="hud-combo" v-if="gameCombo >= 3">连击 ×{{ gameCombo }}</span>
            </div>
            <div class="game-field" @click="onFieldMiss">
              <button
                v-for="orb in orbs"
                :key="orb.id"
                type="button"
                class="orb"
                :class="orb.kind === 'curse' ? 'orb-curse' : 'orb-spirit'"
                :style="{ left: orb.x + '%', top: orb.y + '%' }"
                @click.stop="hitOrb(orb)"
              >{{ orb.kind === 'curse' ? '☠️' : '💎' }}</button>
            </div>
          </template>

          <!-- 结算态 -->
          <template v-else>
            <div class="game-result">
              <span class="result-seal">成</span>
              <h3>聚灵告成</h3>
              <p class="result-line">本局得分 <b>{{ gameResult.score }}</b> · 化作修为 <b class="gain">+{{ gameResult.gain }}</b></p>
              <p v-if="gameResult.breakthrough" class="result-break">🎉 灵气冲关，突破至 <b>{{ gameResult.toRealm }}</b>！</p>
              <p v-else class="result-sub">当前 {{ gameResult.realm }} · 再接再厉</p>
              <button
                type="button"
                class="game-again"
                :disabled="gameRemain > 0 || (gameState.remainingToday ?? 30) <= 0"
                @click="startGame"
              >{{ gameRemain > 0 ? `调息中 ${gameRemain}s` : '再布一阵' }}</button>
              <button type="button" class="game-close" @click="gameResult = null">收 阵</button>
            </div>
          </template>
        </div>

        <p class="game-tip">每 10 分凝 1 点修为 · 点灵石 +10 · 误触血咒符 −15 · 每局至少 10 分方凝实 · 布阵后需调息 {{ gameState.cooldown || 15 }} 秒</p>
      </section>

      <!-- ===== 联动记录 ===== -->
      <section class="tabs-wrap">
        <div class="tabs">
          <button type="button" class="tab" :class="{ active: tab === 'posts' }" @click="loadTab('posts')">
            📜 我的血辩帖 <small class="tab-count">{{ myPosts.length }}</small>
          </button>
          <button type="button" class="tab" :class="{ active: tab === 'searches' }" @click="loadTab('searches')">
            🔍 求索足迹 <small class="tab-count">{{ mySearches.length }}</small>
          </button>
          <button type="button" class="tab" :class="{ active: tab === 'quests' }" @click="loadTab('quests')">
            🗡️ 我的任务牌 <small class="tab-count">{{ myQuests.length }}</small>
          </button>
          <button type="button" class="tab" :class="{ active: tab === 'skills' }" @click="loadTab('skills')">
            📖 已习功法 <small class="tab-count">{{ mySkills.length }}</small>
          </button>
          <button type="button" class="tab" :class="{ active: tab === 'secrets' }" @click="loadTab('secrets')">
            🗝️ 已辟秘境 <small class="tab-count">{{ mySecrets.length }}</small>
          </button>
          <button type="button" class="tab" :class="{ active: tab === 'storage' }" @click="loadTab('storage')">
            🧰 储物空间 <small class="tab-count">{{ myStorage.length }}</small>
          </button>
        </div>

        <!-- 我的帖子 -->
        <template v-if="tab === 'posts'">
          <p v-if="!myPosts.length" class="empty">
            尚无开坛之帖 —— <span class="link" @click="go('forum')">前往血辩台</span> 开第一坛吧
          </p>
          <ul v-else class="post-list">
            <li v-for="p in myPosts" :key="p.id" class="post-row">
              <span class="post-avatar">{{ (profile.nickname || username).slice(0, 1) }}</span>
              <div class="post-main">
                <h3>{{ p.title }}</h3>
                <p class="post-meta">{{ fmtTime(p.createTime) }}</p>
              </div>
              <div class="post-nums">
                <span class="like">♡ {{ p.likes || 0 }}</span>
                <span class="view">{{ p.views || 0 }} 围观</span>
              </div>
            </li>
          </ul>
        </template>

        <!-- 搜索足迹 -->
        <template v-else-if="tab === 'searches'">
          <p v-if="!mySearches.length" class="empty">
            尚无求索记录 —— <span class="link" @click="go('home')">回到首页</span> 搜一搜功法秘闻
          </p>
          <ul v-else class="search-list">
            <li v-for="s in mySearches" :key="s.id" class="search-row">
              <span class="kw">{{ s.keyword }}</span>
              <span class="hit">{{ s.resultCount ?? 0 }} 条机缘</span>
              <span class="time">{{ fmtTime(s.createTime) }}</span>
              <span class="again link" @click="searchAgain(s.keyword)">再寻一次</span>
            </li>
          </ul>
        </template>

        <!-- 我的任务牌（任务阁联动） -->
        <template v-else-if="tab === 'quests'">
          <p v-if="!myQuests.length" class="empty">
            尚未接取任务 —— <span class="link" @click="go('quest')">前往任务阁</span> 领一枚令牌
          </p>
          <ul v-else class="search-list quest-list">
            <li v-for="q in myQuests" :key="q.id" class="search-row quest-row" :class="{ dim: q.status !== 0 }">
              <span class="quest-icon">{{ q.icon || '🗡️' }}</span>
              <span class="kw">{{ q.title }}<small v-if="q.difficulty" class="diff-tag">{{ q.difficulty }}</small><small v-if="q.questType === 'personal'" class="pub-tag">个人 · {{ q.publisher }}</small></span>
              <span class="status-pill" :class="'q-' + q.status">{{ q.statusText }}</span>
              <span class="hit">
                <template v-if="q.status === 1">
                  <template v-if="q.rewardItem">🎁 {{ q.rewardItem }}</template>
                  <template v-else>贡献值 +{{ q.rewardContribution }}<template v-if="q.rewardStones"> · 灵石 +{{ q.rewardStones }}</template></template>
                </template>
                <template v-else-if="q.status === 0">
                  <template v-if="q.questItem">可得 {{ q.questItem }}</template>
                  <template v-else>可得 贡献值 {{ q.questContribution }}<template v-if="q.questStones"> · 灵石 {{ q.questStones }}</template></template>
                </template>
              </span>
              <span class="time">{{ fmtTime(q.status === 1 ? (q.finishTime || q.createTime) : q.createTime) }}</span>
            </li>
          </ul>
        </template>

        <!-- 已辟秘境（秘境联动） -->
        <template v-else-if="tab === 'secrets'">
          <p v-if="!mySecrets.length" class="empty">
            尚未破界 —— <span class="link" @click="go('secret')">前往秘境</span> 开辟第一境
          </p>
          <ul v-else class="search-list skill-list">
            <li v-for="s in mySecrets" :key="s.id" class="search-row skill-row">
              <span class="quest-icon">{{ s.icon || '🗺️' }}</span>
              <span class="kw">{{ s.title }}<small v-if="s.grade" class="diff-tag">{{ s.grade }}</small></span>
              <span class="hit">{{ s.cost > 0 ? `破界耗贡献值 ${s.cost}` : '无主之境 · 随意进出' }}</span>
              <span class="time">{{ fmtTime(s.createTime) }}</span>
            </li>
          </ul>
          <div v-if="mySecretRewards.length" class="reward-history">
            <h3>🗝️ 奇遇手札 · 近期收获</h3>
            <ul class="search-list">
              <li v-for="r in mySecretRewards" :key="r.id" class="search-row reward-row" :class="'r-' + r.rarity">
                <span class="kw">{{ r.rewardName }}<small class="diff-tag">{{ rarityText(r.rarity) }}</small></span>
                <span class="hit" v-if="r.amount > 0">+{{ r.amount }}</span>
                <span class="time">{{ fmtTime(r.createTime) }}</span>
              </li>
            </ul>
          </div>
        </template>

        <!-- 储物空间（秘境探索所得，法宝永久收录） -->
        <template v-else-if="tab === 'storage'">
          <p v-if="!myStorage.length" class="empty">
            储物袋空空如也 —— <span class="link" @click="go('secret')">前往秘境</span> 探宝，法宝自会入袋
          </p>
          <div v-else class="storage-grid">
            <div v-for="t in myStorage" :key="t.id" class="treasure-card" :class="'r-' + t.rarity" :title="t.detail">
              <span class="treasure-icon">{{ t.icon }}</span>
              <div class="treasure-main">
                <h3>{{ t.name }}</h3>
                <p class="treasure-meta">
                  <small class="type-tag">{{ t.typeLabel }}</small>
                  <small class="rarity-tag">{{ rarityText(t.rarity) }}</small>
                  <small v-if="t.rewardType === 'material' && t.edible === false" class="type-tag forge-note">仅可炼宝</small>
                </p>
                <p class="treasure-detail">{{ t.detail }}</p>
                <div v-if="t.rewardType === 'material'" class="storage-acts">
                  <button
                    v-if="t.edible !== false"
                    type="button"
                    class="storage-use consume"
                    :disabled="usingStorageId === t.id"
                    @click="useStorageMaterial(t, 'consume')"
                  >服用增修为</button>
                  <button
                    type="button"
                    class="storage-use forge"
                    :disabled="usingStorageId === t.id"
                    @click="useStorageMaterial(t, 'forge')"
                  >炼宝成器</button>
                </div>
              </div>
              <span class="treasure-time">{{ fmtTime(t.createTime) }}</span>
            </div>
          </div>
        </template>

        <!-- 已习功法（功法阁联动） -->
        <template v-else>
          <p v-if="!mySkills.length" class="empty">
            尚未参悟功法 —— <span class="link" @click="go('skill')">前往功法阁</span> 以贡献值参悟一部
          </p>
          <ul v-else class="search-list skill-list">
            <li v-for="s in mySkills" :key="s.id" class="search-row skill-row">
              <span class="quest-icon">{{ s.icon || '📜' }}</span>
              <span class="kw">{{ s.title }}<small v-if="s.grade" class="diff-tag">{{ s.grade }}</small></span>
              <span class="hit">{{ s.cost > 0 ? `参悟耗贡献值 ${s.cost}` : '秘境 / 坊市所得' }}</span>
              <span class="time">{{ fmtTime(s.createTime) }}</span>
            </li>
          </ul>
        </template>
      </section>
    </template>

    <footer class="page-foot">© 2026 天魔门 · 洞府 · 修行的每一步，皆有印记</footer>
  </div>
</template>

<script setup>
import { computed, onMounted, onUnmounted, ref } from 'vue'
import SectNav from './SectNav.vue'
import { useToast } from '../composables/useToast'
import { fetchMyPosts, fetchMySearches, fetchProfile, saveProfile, playGame } from '../api/profile'
import { REALMS, REALM_THRESHOLD, fullRealm, realmClass, stageOf } from '../utils/realm'
import { fetchMyQuests } from '../api/quest'
import { fetchMySkills } from '../api/skill'
import { fetchMySecrets, fetchSecretStatus, fetchSecretStorage } from '../api/secret'
import { useMarketMaterial } from '../api/market'

const props = defineProps({
  username: { type: String, default: '' }
})

const emit = defineEmits(['nav', 'logout', 'search'])

const { showToast } = useToast()

const HALLS = ['主殿', '血煞堂', '幽冥堂', '千机堂', '执法堂', '炼丹堂']

const error = ref('')
const profile = ref({})
const user = ref({})
const stats = ref({
  postCount: 0, likeCount: 0,
  questActive: 0, questDone: 0, contributionTotal: 0, stonesTotal: 0,
  skillSpent: 0, secretSpent: 0, contributionAvailable: 0,
  cultivation: 0, cultivationPractice: 0, stonesSpent: 0, stonesAvailable: 0,
  marketTradeCount: 0, marketSpent: 0, marketEarned: 0
})

/** 完整境界：大境界 + 按修为折算的小层次 */
const myFullRealm = computed(() =>
  fullRealm(profile.value.realm || '炼气', stageOf(profile.value.realm || '炼气', stats.value.cultivation || 0))
)

/** 修为进度：下一境界门槛与百分比（与 realm.js 同源口径） */
const nextRealm = computed(() => {
  const idx = REALMS.indexOf(profile.value.realm || '炼气')
  return idx >= 0 && idx < REALMS.length - 1 ? REALMS[idx + 1] : ''
})
const nextThreshold = computed(() => {
  const idx = REALMS.indexOf(profile.value.realm || '炼气')
  return idx >= 0 && idx < REALM_THRESHOLD.length - 1 ? REALM_THRESHOLD[idx + 1] : 0
})
const progressPercent = computed(() => {
  const cur = stats.value.cultivation || 0
  const th = nextThreshold.value
  if (!th || th <= 0) return 100
  return Math.max(0, Math.min(100, Math.round((cur / th) * 100)))
})
function fmtNum(n) {
  const v = Number(n || 0)
  return v.toLocaleString('zh-CN')
}

const editing = ref(false)
const saving = ref(false)
const form = ref({ nickname: '', icon: '', realm: '炼气', hall: '血煞堂', bio: '' })

/** 头像字段为 http/https 图片链接时按图片渲染，否则按 emoji 渲染 */
function isImageUrl(value) {
  return typeof value === 'string' && /^https?:\/\/\S+$/i.test(value.trim())
}

const tab = ref('posts')
const myPosts = ref([])
const mySearches = ref([])
const myQuests = ref([])
const mySkills = ref([])
const mySecrets = ref([])
const mySecretRewards = ref([])
const myStorage = ref([])
const usingStorageId = ref(0)

// ===== 聚灵阵小游戏 =====
const gameState = ref({
  bestScore: 0, playsToday: 0, dailyLimit: 30,
  remainingToday: 30, maxGain: 220, cooldown: 15, remainSeconds: 0
})
const gamePlaying = ref(false)
const gameResult = ref(null)
const gameRemain = ref(0)          // 调息倒计时（前端本地，结算后由后端状态校正）
const gameTimeLeft = ref(30)
const gameScore = ref(0)
const gameCombo = ref(0)
const orbs = ref([])
let gameTimer = null
let orbTimer = null
let cooldownTimer = null
let orbSeq = 0
let lastHitAt = 0

/** 稀有度文案（与秘境页一致） */
function rarityText(rarity) {
  return { common: '普通', rare: '稀有', epic: '史诗', legendary: '传说' }[rarity] || '普通'
}

onMounted(load)

onUnmounted(() => {
  clearInterval(gameTimer)
  clearInterval(orbTimer)
  clearInterval(cooldownTimer)
})

async function load() {
  try {
    const data = await fetchProfile(props.username)
    profile.value = data.profile || {}
    user.value = data.user || {}
    stats.value = data.stats || stats.value
    if (data.game) {
      gameState.value = { ...gameState.value, ...data.game }
      gameRemain.value = data.game.remainSeconds || 0
      if (gameRemain.value > 0) startCooldown()
    }
    resetForm()
    loadTab('posts')
    prefetchLists()
  } catch (e) {
    error.value = e.message || '洞府加载失败'
    showToast(error.value)
  }
}

/** 联动列表一次性预取，保证 tab 上的计数准确 */
async function loadTab(key) {
  tab.value = key
  if (key === 'quests') loadQuests()
  if (key === 'skills') loadSkills()
  if (key === 'secrets') loadSecrets()
  if (key === 'storage') loadStorage()
}

async function prefetchLists() {
  try {
    const [posts, searches, quests, skills] = await Promise.all([
      fetchMyPosts(props.username),
      fetchMySearches(props.username),
      fetchMyQuests(props.username).catch(() => []),
      fetchMySkills(props.username).catch(() => [])
    ])
    myPosts.value = posts || []
    mySearches.value = searches || []
    myQuests.value = quests || []
    mySkills.value = skills || []
    // 秘境联动（失败静默：后端未就绪不影响其它 tab）
    loadSecrets()
    loadStorage()
  } catch (e) {
    showToast(e.message || '记录加载失败')
  }
}

/** 已辟秘境 + 奇遇手札（秘境页联动） */
async function loadSecrets() {
  try {
    mySecrets.value = (await fetchMySecrets(props.username)) || []
    const status = await fetchSecretStatus(props.username).catch(() => null)
    mySecretRewards.value = (status && status.recentRewards) || []
  } catch { /* 静默 */ }
}

/** 储物空间（秘境探索所得法宝 / 残篇 / 神通，永久收录） */
async function loadStorage() {
  try {
    myStorage.value = (await fetchSecretStorage(props.username)) || []
  } catch { /* 静默：储物袋未开不影响洞府其它区域 */ }
}

/** 洞府里直接消化妖兽材料：服用增修为 / 炼宝成法器 */
async function useStorageMaterial(item, action) {
  if (usingStorageId.value) return
  usingStorageId.value = item.id
  try {
    const res = await useMarketMaterial(props.username, item.id, action)
    showToast(res?.message || (action === 'forge' ? '法宝已炼成' : '药力已化开'))
    await loadStorage()
    const data = await fetchProfile(props.username).catch(() => null)
    if (data) {
      profile.value = data.profile || profile.value
      stats.value = data.stats || stats.value
    }
  } catch (e) {
    showToast(e.message || '材料折腾坏了')
  } finally {
    usingStorageId.value = 0
  }
}

// ===== 聚灵阵小游戏逻辑 =====

/** 刷新游戏状态（冷却 / 今日次数 / 最佳分），不重排洞府其它数据 */
async function refreshGameState() {
  try {
    const data = await fetchProfile(props.username)
    if (data?.game) gameState.value = { ...gameState.value, ...data.game }
  } catch { /* 静默：状态刷新失败不影响游戏 */ }
}

/** 开一局：重置计分板，30 秒倒计时，每 700ms 刷一批灵石/血咒符 */
function startGame() {
  if (gamePlaying.value) return
  if (gameRemain.value > 0 || (gameState.value.remainingToday ?? 30) <= 0) return
  gamePlaying.value = true
  gameResult.value = null
  gameScore.value = 0
  gameCombo.value = 0
  gameTimeLeft.value = 30
  orbs.value = []
  lastHitAt = 0
  spawnOrbs()

  gameTimer = setInterval(() => {
    gameTimeLeft.value -= 1
    if (gameTimeLeft.value <= 0) {
      gameTimeLeft.value = 0
      endGame()
    }
  }, 1000)
  orbTimer = setInterval(spawnOrbs, 700)
}

/** 生成一批可点目标：2~4 灵石 + 0~2 血咒符，随机分布 */
function spawnOrbs() {
  const spiritCount = 2 + Math.floor(Math.random() * 3) // 2~4
  const curseCount = Math.floor(Math.random() * 3)       // 0~2
  const batch = []
  for (let i = 0; i < spiritCount; i++) {
    batch.push({ id: ++orbSeq, kind: 'spirit', x: 8 + Math.random() * 84, y: 12 + Math.random() * 72 })
  }
  for (let i = 0; i < curseCount; i++) {
    batch.push({ id: ++orbSeq, kind: 'curse', x: 8 + Math.random() * 84, y: 12 + Math.random() * 72 })
  }
  orbs.value = batch
}

/** 点中目标：灵石 +10（连击加成），血咒符 -15 并断连击 */
function hitOrb(orb) {
  if (!gamePlaying.value) return
  const now = Date.now()
  if (orb.kind === 'curse') {
    gameScore.value = Math.max(0, gameScore.value - 15)
    gameCombo.value = 0
  } else {
    gameCombo.value = now - lastHitAt < 900 ? gameCombo.value + 1 : 1
    lastHitAt = now
    const bonus = gameCombo.value >= 5 ? 5 : (gameCombo.value >= 3 ? 2 : 0)
    gameScore.value += 10 + bonus
  }
  orbs.value = orbs.value.filter(o => o.id !== orb.id)
}

/** 点空：断连击 */
function onFieldMiss() {
  if (gamePlaying.value) gameCombo.value = 0
}

/** 局终：停止计时，提交得分结算修为 */
async function endGame() {
  gamePlaying.value = false
  clearInterval(gameTimer)
  clearInterval(orbTimer)
  orbs.value = []
  const score = gameScore.value
  try {
    const res = await playGame(props.username, score)
    gameResult.value = res
    // 更新修为与境界显示
    stats.value = { ...stats.value, cultivation: res.cultivation }
    profile.value = { ...profile.value, realm: res.realm }
    showToast(res.breakthrough ? `突破至 ${res.toRealm}！` : `修为 +${res.gain}`)
    await refreshGameState()
    startCooldown()
  } catch (e) {
    // 结算失败（如分数太低）：回退到待机态，不吞提示
    gameResult.value = null
    showToast(e.message || '聚灵失败')
    await refreshGameState()
    if ((gameState.value.remainSeconds || 0) > 0) startCooldown()
  }
}

/** 本地调息倒计时（与后端 cooldown 对齐）；先清旧计时器，避免多次调用叠加导致倒计时翻倍 */
function startCooldown() {
  clearInterval(cooldownTimer)
  gameRemain.value = Math.max(gameRemain.value, gameState.value.remainSeconds || gameState.value.cooldown || 15)
  cooldownTimer = setInterval(() => {
    gameRemain.value -= 1
    if (gameRemain.value <= 0) {
      gameRemain.value = 0
      clearInterval(cooldownTimer)
      cooldownTimer = null
    }
  }, 1000)
}

/** 切到「我的任务牌」时刷新，拿到任务阁里的最新进度 */
async function loadQuests() {
  try {
    myQuests.value = (await fetchMyQuests(props.username)) || []
  } catch (e) {
    showToast(e.message || '任务牌加载失败')
  }
}

/** 切到「已习功法」时刷新，拿到功法阁里的最新参悟 */
async function loadSkills() {
  try {
    mySkills.value = (await fetchMySkills(props.username)) || []
  } catch (e) {
    showToast(e.message || '功法记录加载失败')
  }
}

function resetForm() {
  form.value = {
    nickname: profile.value.nickname || props.username,
    icon: profile.value.icon || '🧙',
    realm: profile.value.realm || '炼气',
    hall: profile.value.hall || '血煞堂',
    bio: profile.value.bio || ''
  }
}

function cancelEdit() {
  resetForm()
  editing.value = false
}

async function submit() {
  if (saving.value) return
  saving.value = true
  try {
    const saved = await saveProfile({ username: props.username, ...form.value })
    profile.value = saved || profile.value
    editing.value = false
    // 通知顶部导航即时同步新头像（无需刷新或切页）
    window.dispatchEvent(new CustomEvent('profile-updated', {
      detail: { username: props.username, icon: profile.value.icon }
    }))
    showToast('档案已封存')
  } catch (e) {
    showToast(e.message || '封存失败')
  } finally {
    saving.value = false
  }
}

/** 搜索足迹「再寻一次」：联动跳回首页并自动搜索 */
function searchAgain(keyword) {
  emit('search', keyword)
}

function go(key) {
  emit('nav', key)
}

function fmtDate(s) {
  return s ? String(s).slice(0, 10) : '不详'
}

function fmtTime(s) {
  return s ? String(s).slice(0, 16).replace('T', ' ') : ''
}

</script>

<style scoped>
.page {
  position: relative;
  width: 100%;
  max-width: 1320px;
  margin: 0 auto;
  /* 半透明面板：与宗门各堂一致，全屏背景透出 */
  background: rgba(8, 5, 12, .20);
  border: 1px solid rgba(196, 154, 92, .18);
  border-radius: 22px;
  overflow: hidden;
  box-shadow:
    0 0 0 1px rgba(212, 175, 55, .06),
    0 24px 60px rgba(0, 0, 0, .50),
    0 0 50px rgba(200, 16, 46, .12);
}

/* ===== 榜名同款头部 ===== */
.hero {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 16px;
  padding: 34px 32px 22px;
}

.hero-seal {
  width: 52px;
  height: 52px;
  border-radius: 12px;
  display: grid;
  place-items: center;
  font-family: "STKaiti", "KaiTi", serif;
  font-size: 30px;
  font-weight: 700;
  color: #f7e9c4;
  background: linear-gradient(145deg, #8c0f1d, #c8102e);
  border: 2px solid var(--gold);
  box-shadow: 0 4px 18px rgba(200, 16, 46, .5), inset 0 0 10px rgba(0, 0, 0, .35);
  transform: rotate(-6deg);
  flex-shrink: 0;
}

.hero h1 {
  font-family: "STKaiti", "KaiTi", serif;
  font-size: 26px;
  font-weight: 700;
  letter-spacing: 4px;
  color: #f3e8d6;
  text-shadow: 0 2px 18px rgba(200, 16, 46, .45);
  margin: 0;
}

.hero-desc {
  font-size: 13px;
  letter-spacing: 2px;
  color: rgba(226, 196, 110, .92);
  text-shadow: 0 1px 8px rgba(0, 0, 0, .75);
  margin: 6px 0 0;
}

/* ===== 修为进度条 ===== */
.cultivation-bar {
  margin: 0 32px 18px;
  padding: 16px 20px 14px;
  border-radius: 14px;
  border: 1px solid rgba(196, 154, 92, .3);
  background:
    radial-gradient(90% 140% at 12% -30%, rgba(200, 16, 46, .2), transparent 60%),
    rgba(10, 7, 15, .78);
  box-shadow: inset 0 0 20px rgba(0, 0, 0, .4);
}
.cb-head {
  display: flex;
  align-items: baseline;
  gap: 14px;
  flex-wrap: wrap;
  margin-bottom: 10px;
}
.cb-title {
  font-family: "STKaiti", "KaiTi", serif;
  font-size: 16px;
  font-weight: 700;
  letter-spacing: 2px;
  color: #f3e8d6;
}
.cb-realm {
  padding: 2px 10px;
  border-radius: 99px;
  font-size: 12px;
  color: #ffd27a;
  background: rgba(200, 16, 46, .22);
  border: 1px solid rgba(230, 180, 100, .45);
}
.cb-num {
  margin-left: auto;
  font-size: 13px;
  color: rgba(233, 221, 205, .7);
  font-variant-numeric: tabular-nums;
}
.cb-track {
  height: 12px;
  border-radius: 99px;
  background: rgba(0, 0, 0, .55);
  border: 1px solid rgba(196, 154, 92, .25);
  overflow: hidden;
  box-shadow: inset 0 1px 4px rgba(0, 0, 0, .7);
}
.cb-fill {
  height: 100%;
  border-radius: 99px;
  background: linear-gradient(90deg, #8c0f1d, #c8102e 55%, #ff6a3d);
  box-shadow: 0 0 12px rgba(255, 90, 50, .55);
  transition: width .5s ease;
}
.cb-hint {
  margin: 9px 0 0;
  font-size: 12px;
  line-height: 1.6;
  color: rgba(233, 221, 205, .55);
}
.cb-hint b { color: #ffd27a; font-weight: 600; }

/* ===== 区块标题 ===== */
.stats-head,
.section-head {
  display: flex;
  align-items: baseline;
  gap: 12px;
  flex-wrap: wrap;
  margin: 0 32px 12px;
  padding-bottom: 8px;
  border-bottom: 1px dashed rgba(196, 154, 92, .22);
}
.stats-head h2,
.section-head h2 {
  margin: 0;
  font-family: "STKaiti", "KaiTi", serif;
  font-size: 19px;
  letter-spacing: 4px;
  color: #f3e8d6;
}
.stats-head span,
.section-sub {
  margin: 0;
  font-size: 12px;
  color: rgba(233, 221, 205, .5);
  letter-spacing: 1px;
}

/* ===== 档案卡 ===== */
.profile-card {
  display: flex;
  align-items: center;
  gap: 20px;
  margin: 0 32px 18px;
  padding: 20px 24px;
  background: rgba(10, 7, 15, .78);
  border: 1px solid var(--border);
  border-radius: 16px;
}

.avatar-big {
  width: 76px;
  height: 76px;
  border-radius: 50%;
  display: grid;
  place-items: center;
  font-size: 38px;
  line-height: 1;
  overflow: hidden;
  background: rgba(0, 0, 0, .45);
  border: 2px solid var(--gold);
  box-shadow: 0 0 22px rgba(200, 16, 46, .35);
  cursor: pointer;
  flex-shrink: 0;
  transition: box-shadow .18s, transform .18s;
}

.avatar-big:hover { box-shadow: 0 0 30px rgba(200, 16, 46, .55); }
.avatar-big.editing { transform: scale(1.05); box-shadow: 0 0 30px rgba(212, 175, 55, .5); }

.avatar-img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
  border-radius: 50%;
}

.profile-main { flex: 1; min-width: 0; }

.name-line {
  display: flex;
  align-items: center;
  gap: 10px;
  flex-wrap: wrap;
}

.name-line h2 {
  font-family: "STKaiti", "KaiTi", serif;
  font-size: 22px;
  letter-spacing: 2px;
  color: #f3e8d6;
  margin: 0;
  text-shadow: 0 2px 12px rgba(200, 16, 46, .35);
}

.realm-pill {
  padding: 3px 12px;
  font-size: 12px;
  letter-spacing: 2px;
  border-radius: 999px;
  border: 1px solid var(--border-strong);
  color: var(--text-soft);
  background: rgba(12, 8, 18, .6);
}

.r-mozun { color: #ffd76a; border-color: var(--gold); background: linear-gradient(135deg, rgba(140, 15, 29, .8), rgba(200, 16, 46, .6)); box-shadow: 0 0 12px rgba(200, 16, 46, .4); }
.r-dujie { color: #e23a4e; border-color: rgba(226, 58, 78, .6); }
.r-dacheng { color: #ff8a5c; border-color: rgba(255, 138, 92, .5); }
.r-heti { color: #d4af37; border-color: rgba(212, 175, 55, .5); }
.r-lianxu { color: #9fd0ff; border-color: rgba(159, 208, 255, .4); }
.r-huashen { color: #b48aff; border-color: rgba(180, 138, 255, .4); }
.r-low { color: var(--text-soft); }

.hall-tag {
  font-size: 11px;
  letter-spacing: 1px;
  color: rgba(212, 175, 55, .8);
  border: 1px dashed rgba(212, 175, 55, .4);
  border-radius: 8px;
  padding: 2px 8px;
}

.uname-line {
  font-size: 12px;
  color: rgba(200, 188, 172, .8);
  letter-spacing: 1px;
  margin: 6px 0 0;
}

.bio {
  font-size: 13px;
  color: rgba(240, 230, 216, .92);
  letter-spacing: 1px;
  margin: 8px 0 0;
}

.edit-btn {
  padding: 8px 16px;
  border: 1px solid var(--border-strong);
  border-radius: 9px;
  background: rgba(12, 8, 18, .6);
  color: var(--text-soft);
  font-family: inherit;
  font-size: 13px;
  letter-spacing: 2px;
  cursor: pointer;
  flex-shrink: 0;
  transition: color .18s, border-color .18s;
}

.edit-btn:hover { color: var(--gold-soft); border-color: var(--gold); }

/* ===== 修改表单 ===== */
.edit-panel {
  margin: 0 32px 18px;
  padding: 18px 20px;
  background: rgba(12, 8, 18, .82);
  border: 1px solid rgba(196, 154, 92, .28);
  border-radius: 14px;
}

.form-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 12px 16px;
}

.field { display: flex; flex-direction: column; gap: 6px; }

.field span {
  font-size: 12px;
  letter-spacing: 2px;
  color: var(--gold-soft);
}

.field input,
.field select {
  padding: 9px 12px;
  border: 1px solid var(--border);
  border-radius: 9px;
  background: rgba(8, 5, 12, .85);
  color: var(--text);
  font-family: inherit;
  font-size: 14px;
  letter-spacing: 1px;
  outline: none;
  transition: border-color .18s;
}

.field input:focus,
.field select:focus { border-color: var(--gold); }

.field-wide { grid-column: 1 / -1; }

.form-actions {
  display: flex;
  justify-content: flex-end;
  gap: 10px;
  margin-top: 14px;
}

.btn-ghost {
  padding: 8px 18px;
  border: 1px solid var(--border-strong);
  border-radius: 9px;
  background: transparent;
  color: var(--text-soft);
  font-family: inherit;
  letter-spacing: 2px;
  cursor: pointer;
}

.btn-ghost:hover { color: var(--text); border-color: var(--gold); }

.btn-primary {
  padding: 8px 18px;
  border: 1px solid var(--gold);
  border-radius: 9px;
  background: linear-gradient(135deg, rgba(140, 15, 29, .85), rgba(200, 16, 46, .65));
  color: #f7e9c4;
  font-family: inherit;
  letter-spacing: 2px;
  cursor: pointer;
  box-shadow: 0 4px 14px rgba(200, 16, 46, .35);
}

.btn-primary:disabled { opacity: .6; cursor: wait; }

/* ===== 修行统计 ===== */
.stats-row {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(190px, 1fr));
  gap: 12px;
  margin: 0 32px 22px;
}

.stat {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 3px;
  padding: 16px 10px 12px;
  background: rgba(10, 7, 15, .78);
  border: 1px solid var(--border);
  border-radius: 14px;
}

.stat b {
  font-size: 26px;
  font-family: "STKaiti", "KaiTi", serif;
  color: #f3e8d6;
  text-shadow: 0 0 16px rgba(200, 16, 46, .45);
}

.stat-sub {
  display: inline-block;
  margin-left: 6px;
  font-size: 12px;
  font-style: normal;
  color: rgba(226, 196, 110, .85);
  vertical-align: middle;
}

.stat span {
  font-size: 12px;
  letter-spacing: 2px;
  color: var(--text-soft);
}

.stat-link {
  font-size: 11px;
  color: rgba(212, 175, 55, .7);
  cursor: pointer;
  margin-top: 3px;
}

.stat-link:hover { color: var(--gold-soft); }

.stat-dim {
  font-size: 11px;
  color: var(--text-dim);
  margin-top: 3px;
}

/* ===== 聚灵阵小游戏 ===== */
.game-wrap {
  margin: 0 32px 24px;
  padding: 18px 22px 16px;
  border-radius: 16px;
  border: 1px solid rgba(196, 154, 92, .28);
  background:
    radial-gradient(80% 120% at 100% -20%, rgba(200, 16, 46, .18), transparent 60%),
    rgba(10, 7, 15, .8);
  box-shadow: inset 0 0 24px rgba(0, 0, 0, .45);
}
.game-wrap .section-head { margin: 0 0 12px; }

.game-meta {
  display: flex;
  gap: 10px;
  flex-wrap: wrap;
  margin-bottom: 12px;
}
.meta-item {
  padding: 4px 12px;
  border-radius: 99px;
  font-size: 12px;
  letter-spacing: .5px;
  color: rgba(233, 221, 205, .7);
  background: rgba(255, 255, 255, .04);
  border: 1px solid rgba(196, 154, 92, .25);
}
.meta-item b { color: #ffd27a; font-weight: 700; }

.game-board {
  position: relative;
  min-height: 300px;
  border-radius: 14px;
  border: 1px solid rgba(196, 154, 92, .22);
  background:
    radial-gradient(60% 80% at 50% 50%, rgba(90, 12, 30, .35), transparent 70%),
    repeating-linear-gradient(0deg, rgba(255,255,255,.015) 0 1px, transparent 1px 28px),
    repeating-linear-gradient(90deg, rgba(255,255,255,.015) 0 1px, transparent 1px 28px),
    rgba(6, 4, 10, .8);
  overflow: hidden;
}
.game-board.playing { cursor: crosshair; }

/* 待机 / 结算态 */
.game-idle,
.game-result {
  position: absolute;
  inset: 0;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 10px;
  text-align: center;
  padding: 20px;
}
.idle-sigil,
.result-seal {
  width: 62px;
  height: 62px;
  border-radius: 14px;
  display: grid;
  place-items: center;
  font-family: "STKaiti", "KaiTi", serif;
  font-size: 34px;
  font-weight: 700;
  color: #f7e9c4;
  background: linear-gradient(145deg, #6b0a16, #c8102e 70%, #8c0f1d);
  border: 2px solid var(--gold);
  box-shadow: 0 0 24px rgba(200, 16, 46, .55), inset 0 0 12px rgba(0, 0, 0, .45);
  animation: seal-pulse 3.6s ease-in-out infinite;
}
@keyframes seal-pulse {
  0%, 100% { box-shadow: 0 0 18px rgba(200, 16, 46, .45), inset 0 0 12px rgba(0, 0, 0, .45); }
  50% { box-shadow: 0 0 32px rgba(200, 16, 46, .8), inset 0 0 12px rgba(0, 0, 0, .45); }
}
.game-idle h3,
.game-result h3 {
  margin: 4px 0 0;
  font-family: "STKaiti", "KaiTi", serif;
  font-size: 20px;
  letter-spacing: 3px;
  color: #f3e8d6;
}
.game-idle p,
.game-result p {
  margin: 0;
  font-size: 13px;
  color: rgba(233, 221, 205, .62);
}
.game-idle p b { color: #ffd27a; }

.game-start,
.game-again {
  margin-top: 6px;
  padding: 10px 34px;
  border-radius: 10px;
  border: 1px solid rgba(230, 180, 100, .6);
  background: linear-gradient(135deg, #7a0f1d, #c8102e 75%);
  color: #ffeccc;
  font-family: inherit;
  font-size: 16px;
  font-weight: 700;
  letter-spacing: 4px;
  cursor: pointer;
  box-shadow: 0 4px 18px rgba(200, 16, 46, .4);
  transition: filter .18s, transform .18s;
}
.game-start:hover:not(:disabled),
.game-again:hover:not(:disabled) { filter: brightness(1.15); transform: translateY(-2px); }
.game-start:disabled,
.game-again:disabled { opacity: .5; cursor: not-allowed; filter: grayscale(.5); }
.game-close {
  padding: 4px 14px;
  border-radius: 8px;
  border: 1px solid rgba(196, 154, 92, .35);
  background: rgba(12, 8, 18, .7);
  color: var(--gold-soft);
  font-family: inherit;
  font-size: 12px;
  letter-spacing: 2px;
  cursor: pointer;
}
.game-close:hover { background: rgba(140, 15, 29, .45); color: #ffeccc; }

.result-line { font-size: 14px !important; margin-top: 2px !important; }
.result-line b { color: #ffe9a8; font-size: 16px; }
.result-line b.gain { color: #8fe0bd; text-shadow: 0 0 10px rgba(143, 224, 189, .5); }
.result-break { color: #ffd27a !important; font-weight: 700; }
.result-sub { font-size: 12px !important; color: rgba(233, 221, 205, .45) !important; }

/* 进行中 HUD */
.game-hud {
  position: absolute;
  top: 0; left: 0; right: 0;
  display: flex;
  align-items: center;
  gap: 16px;
  padding: 10px 16px;
  z-index: 2;
  font-size: 14px;
  color: #f3e8d6;
  background: linear-gradient(180deg, rgba(6, 4, 10, .9), transparent);
}
.hud-time { font-variant-numeric: tabular-nums; font-weight: 700; color: #ffd27a; }
.hud-score b { font-size: 18px; color: #8fe0bd; text-shadow: 0 0 10px rgba(143, 224, 189, .5); }
.hud-combo {
  padding: 2px 10px;
  border-radius: 99px;
  font-size: 12px;
  color: #ffd27a;
  background: rgba(200, 16, 46, .35);
  border: 1px solid rgba(230, 180, 100, .5);
}

/* 灵石 / 血咒符 */
.game-field { position: absolute; inset: 0; }
.orb {
  position: absolute;
  width: 46px;
  height: 46px;
  transform: translate(-50%, -50%);
  border-radius: 12px;
  display: grid;
  place-items: center;
  font-size: 24px;
  cursor: pointer;
  user-select: none;
  transition: transform .1s, box-shadow .18s;
  animation: orb-in .2s ease-out;
}
@keyframes orb-in {
  from { transform: translate(-50%, -50%) scale(.4); opacity: 0; }
  to { transform: translate(-50%, -50%) scale(1); opacity: 1; }
}
.orb:hover { transform: translate(-50%, -50%) scale(1.15); }
.orb-spirit {
  background: radial-gradient(circle at 50% 40%, rgba(120, 220, 180, .3), rgba(10, 40, 30, .85));
  border: 1px solid rgba(143, 224, 189, .7);
  box-shadow: 0 0 16px rgba(143, 224, 189, .45);
}
.orb-curse {
  background: radial-gradient(circle at 50% 40%, rgba(200, 16, 46, .35), rgba(40, 6, 12, .9));
  border: 1px solid rgba(255, 90, 90, .6);
  box-shadow: 0 0 16px rgba(200, 16, 46, .5);
}

.game-tip {
  margin: 10px 0 0;
  font-size: 11px;
  line-height: 1.6;
  color: rgba(226, 196, 110, .65);
  text-align: center;
}

/* ===== 联动记录 ===== */
.tabs-wrap { padding: 0 32px 24px; }

.tabs {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin-bottom: 14px;
}

.tab {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  padding: 8px 18px;
  border: 1px solid var(--border);
  border-radius: 999px;
  background: rgba(12, 8, 18, .72);
  color: var(--text-soft);
  font-family: inherit;
  font-size: 14px;
  letter-spacing: 2px;
  cursor: pointer;
  transition: color .18s, border-color .18s, background .18s;
}

.tab:hover { color: var(--gold-soft); border-color: var(--gold); }

.tab.active {
  color: #f7e9c4;
  border-color: var(--gold);
  background: linear-gradient(135deg, rgba(140, 15, 29, .7), rgba(200, 16, 46, .5));
  box-shadow: 0 0 14px rgba(200, 16, 46, .3);
}

.tab-count { font-size: 11px; color: var(--text-dim); letter-spacing: 0; }

.empty {
  text-align: center;
  font-size: 13px;
  color: var(--text-soft);
  letter-spacing: 1px;
  padding: 22px 0;
}

.link { color: var(--gold-soft); cursor: pointer; }
.link:hover { text-decoration: underline; }

/* 我的帖子列表（对齐论道风格） */
.post-list,
.search-list {
  list-style: none;
  margin: 0;
  padding: 0;
  border: 1px solid var(--border);
  border-radius: 14px;
  overflow: hidden;
}

.post-row,
.search-row {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 12px 16px;
  background: rgba(10, 7, 15, .78);
  transition: background .15s;
}

.post-row + .post-row,
.search-row + .search-row { border-top: 1px solid var(--border); }
.post-row:hover,
.search-row:hover { background: rgba(28, 18, 36, .65); }

.post-avatar {
  width: 38px;
  height: 38px;
  border-radius: 50%;
  display: grid;
  place-items: center;
  font-size: 16px;
  font-weight: 700;
  color: #f7e9c4;
  background: linear-gradient(145deg, #8c0f1d, #c8102e);
  border: 1px solid var(--gold);
  flex-shrink: 0;
}

.post-main { flex: 1; min-width: 0; }

.post-main h3 {
  font-size: 14px;
  color: #f3e8d6;
  letter-spacing: 1px;
  margin: 0 0 3px;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.post-meta {
  font-size: 12px;
  color: var(--text-dim);
  letter-spacing: 1px;
  margin: 0;
}

.post-nums {
  display: flex;
  flex-direction: column;
  align-items: flex-end;
  gap: 2px;
  flex-shrink: 0;
}

.like { font-size: 13px; color: rgba(226, 58, 78, .9); }
.view { font-size: 11px; color: var(--text-dim); }

/* 搜索足迹列表 */
.kw {
  flex: 1;
  min-width: 0;
  font-size: 14px;
  letter-spacing: 1px;
  color: #f3e8d6;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.hit {
  font-size: 12px;
  color: rgba(212, 175, 55, .75);
  flex-shrink: 0;
}

.time {
  font-size: 12px;
  color: var(--text-dim);
  flex-shrink: 0;
}

/* 任务牌 tab（任务阁联动） */
.quest-icon { font-size: 18px; line-height: 1; flex-shrink: 0; }

.quest-row.dim { opacity: .55; }

.diff-tag {
  margin-left: 8px;
  padding: 1px 7px;
  font-size: 11px;
  border-radius: 999px;
  border: 1px solid rgba(212, 175, 55, .4);
  color: rgba(226, 196, 110, .85);
  vertical-align: middle;
}

/* 已辟秘境 tab（秘境联动）：奇遇手札 + 稀有度配色 */
.reward-history {
  margin-top: 14px;
  padding-top: 12px;
  border-top: 1px dashed rgba(196, 154, 92, .3);
}

.reward-history h3 {
  font-family: "STKaiti", "KaiTi", serif;
  font-size: 14px;
  letter-spacing: 2px;
  color: var(--gold-soft);
  margin: 0 0 10px;
}

.reward-row.r-rare { border-left: 2px solid rgba(74, 168, 255, .6); }
.reward-row.r-epic { border-left: 2px solid rgba(176, 108, 255, .65); background: rgba(50, 20, 70, .18); }
.reward-row.r-legendary {
  border-left: 2px solid rgba(255, 176, 55, .7);
  background: rgba(90, 45, 8, .16);
}

.reward-row .hit { color: #ffe9a8; font-weight: 700; }

/* 储物空间 tab（秘境探索所得法宝格） */
.storage-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(240px, 1fr));
  gap: 10px;
}

.treasure-card {
  position: relative;
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 10px 12px;
  border: 1px solid rgba(196, 154, 92, .28);
  border-left: 3px solid rgba(196, 154, 92, .45);
  border-radius: 8px;
  background: rgba(28, 16, 14, .35);
  transition: border-color .25s, background .25s, transform .25s;
}

.treasure-card:hover { transform: translateY(-2px); }

/* 稀有度配色：与奇遇手札同体系 */
.treasure-card.r-rare { border-left-color: rgba(74, 168, 255, .65); background: rgba(16, 34, 58, .35); }
.treasure-card.r-epic { border-left-color: rgba(176, 108, 255, .7); background: rgba(50, 20, 70, .28); }
.treasure-card.r-legendary {
  border-left-color: rgba(255, 176, 55, .8);
  background: rgba(90, 45, 8, .25);
  box-shadow: 0 0 12px rgba(255, 176, 55, .18);
}

.treasure-icon {
  font-size: 24px;
  line-height: 1;
  flex-shrink: 0;
  filter: drop-shadow(0 0 4px rgba(212, 175, 55, .35));
}

.treasure-main { flex: 1; min-width: 0; }

.treasure-main h3 {
  margin: 0;
  font-family: "STKaiti", "KaiTi", serif;
  font-size: 15px;
  letter-spacing: 1px;
  color: var(--gold-soft);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.treasure-meta { margin: 3px 0 0; display: flex; gap: 6px; }

.type-tag,
.rarity-tag {
  font-size: 11px;
  padding: 0 6px;
  border-radius: 999px;
  border: 1px solid rgba(212, 175, 55, .35);
  color: rgba(226, 196, 110, .85);
}

.treasure-card.r-rare .rarity-tag { color: #9cccff; border-color: rgba(74, 168, 255, .5); }
.treasure-card.r-epic .rarity-tag { color: #d0a6ff; border-color: rgba(176, 108, 255, .5); }
.treasure-card.r-legendary .rarity-tag {
  color: #ffd27a;
  border-color: rgba(255, 176, 55, .6);
  background: rgba(255, 176, 55, .12);
}

.treasure-detail {
  margin: 4px 0 0;
  font-size: 12px;
  color: var(--text-dim);
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.forge-note {
  color: #c3b0f5;
  border-color: rgba(170, 130, 245, .45);
  background: rgba(91, 50, 160, .18);
}

.storage-acts {
  display: flex;
  gap: 6px;
  margin-top: 8px;
}

.storage-use {
  padding: 4px 10px;
  border-radius: 7px;
  font-family: inherit;
  font-size: 12px;
  letter-spacing: 1px;
  cursor: pointer;
}

.storage-use:disabled { opacity: .5; cursor: wait; }

.storage-use.consume {
  color: #ffd6c2;
  background: rgba(150, 50, 25, .35);
  border: 1px solid rgba(230, 130, 90, .5);
}

.storage-use.forge {
  color: #d9c8ff;
  background: rgba(91, 50, 160, .32);
  border: 1px solid rgba(180, 140, 255, .5);
}

.treasure-time {
  font-size: 11px;
  color: var(--text-dim);
  flex-shrink: 0;
  writing-mode: vertical-rl;
  letter-spacing: 1px;
  opacity: .7;
}

.pub-tag {
  margin-left: 6px;
  padding: 1px 7px;
  font-size: 11px;
  border-radius: 999px;
  color: #c9b6ff;
  border: 1px solid rgba(180, 138, 255, .4);
  vertical-align: middle;
}

.status-pill {
  padding: 2px 10px;
  font-size: 11px;
  letter-spacing: 1px;
  border-radius: 999px;
  border: 1px solid var(--border-strong);
  color: var(--text-soft);
  flex-shrink: 0;
}

.status-pill.q-0 {
  color: #e2c46e;
  border-color: rgba(226, 196, 110, .5);
  background: rgba(226, 196, 110, .08);
}

.status-pill.q-1 {
  color: #9fd0a8;
  border-color: rgba(159, 208, 168, .5);
  background: rgba(159, 208, 168, .08);
}

.status-pill.q-2 { color: var(--text-dim); }

.again {
  font-size: 12px;
  flex-shrink: 0;
}

/* ===== 页脚 / 响应式 ===== */
.page-foot {
  padding: 16px 32px 20px;
  text-align: center;
  font-size: 12px;
  letter-spacing: 1px;
  color: rgba(212, 175, 55, .5);
  border-top: 1px solid var(--border);
}

@media (max-width: 780px) {
  .hero { padding: 26px 18px 18px; }
  .hero h1 { font-size: 21px; letter-spacing: 2px; }
  .profile-card { margin: 0 18px 14px; flex-wrap: wrap; }
  .cultivation-bar { margin: 0 18px 16px; padding: 14px 16px 12px; }
  .stats-head, .section-head { margin: 0 18px 10px; }
  .stats-row { grid-template-columns: repeat(2, 1fr); margin: 0 18px 18px; }
  .game-wrap { margin: 0 18px 20px; padding: 16px 14px 14px; }
  .game-board { min-height: 280px; }
  .game-meta { gap: 6px; }
  .meta-item { font-size: 11px; padding: 3px 9px; }
  .tabs-wrap { padding: 0 18px 20px; }
  .form-grid { grid-template-columns: 1fr; }
  .time { display: none; }
  .view { display: none; }
  .status-pill { display: none; }
}
</style>
