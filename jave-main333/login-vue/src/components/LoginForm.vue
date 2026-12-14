<template>
  <main class="form-side">
    <div class="form-head">
      <h2>接入收容局</h2>
      <p>诡异复苏之世，唯有规则能保命</p>
    </div>

    <form novalidate :aria-busy="loading" @submit.prevent="handleSubmit">
      <div class="field" :class="{ error: errors.username }">
        <label for="username">调查员编号</label>
        <div class="input-box">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2" />
            <circle cx="12" cy="7" r="4" />
          </svg>
          <input
            id="username"
            ref="usernameInput"
            v-model.trim="form.username"
            type="text"
            placeholder="请输入调查员编号"
            autocomplete="username"
            :aria-invalid="errors.username"
            aria-describedby="username-tip"
            @input="clearError('username')"
          >
        </div>
        <div id="username-tip" class="err-tip">{{ usernameTip }}</div>
      </div>

      <div class="field" :class="{ error: errors.password }">
        <label for="password">接入密钥</label>
        <div class="input-box">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <rect x="3" y="11" width="18" height="11" rx="2" />
            <path d="M7 11V7a5 5 0 0 1 10 0v4" />
          </svg>
          <input
            id="password"
            v-model="form.password"
            :type="showPassword ? 'text' : 'password'"
            placeholder="请输入接入密钥"
            autocomplete="current-password"
            :aria-invalid="errors.password"
            aria-describedby="password-tip"
            @input="clearError('password')"
          >
          <button type="button" class="toggle-eye" :aria-label="showPassword ? '隐藏密码' : '显示密码'" @click="showPassword = !showPassword">
            <svg v-if="!showPassword" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
              <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z" />
              <circle cx="12" cy="12" r="3" />
            </svg>
            <svg v-else viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
              <path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 1 1-4.24-4.24" />
              <line x1="1" y1="1" x2="23" y2="23" />
            </svg>
          </button>
        </div>
        <div id="password-tip" class="err-tip">{{ passwordTip }}</div>
      </div>

      <div v-if="serverError" class="server-error" role="alert">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
          <circle cx="12" cy="12" r="9" />
          <path d="M12 8v5M12 16.5v.01" />
        </svg>
        <span>{{ serverError }}</span>
      </div>

      <div v-if="showForgot" class="forgot-panel" role="note">
        <p>收容局暂不开放密钥重置。若遗忘密钥，可先用试炼编号 <b>admin / test</b>（密钥 <b>123456</b>）接入；自设编号需联系收容局执事重置。</p>
        <button type="button" @click="showForgot = false">知道了</button>
      </div>

      <div class="row-between">
        <label class="remember" title="记住编号，下次打开自动填入">
          <input id="remember" v-model="form.remember" type="checkbox"> 记住编号
        </label>
        <a href="#" class="forgot" @click.prevent="showForgot = !showForgot">{{ showForgot ? '收起提示' : '密钥遗失？' }}</a>
      </div>

      <button type="submit" class="btn" :class="{ loading }" :disabled="loading">
        <span v-if="loading" class="spinner" aria-hidden="true"></span>
        {{ loading ? '接入中…' : '接 入' }}
      </button>
    </form>

    <p class="signup">尚无编号？<a href="#" @click.prevent="emit('signup')">申请入职</a></p>
  </main>
</template>

<script setup>
import { reactive, ref, onMounted } from 'vue'
import { useToast } from '../composables/useToast'
import { login } from '../api/auth'

// 只记住调查员编号，不存密钥；后端目前不消费 remember 字段，持久化逻辑放在前端
const REMEMBER_KEY = 'jiyou_remembered_username'

const props = defineProps({
  // 注册成功后回填用户名（可选）
  initialUsername: {
    type: String,
    default: ''
  }
})

const emit = defineEmits(['success', 'signup'])

const { showToast } = useToast()

const form = reactive({
  username: props.initialUsername,
  password: '',
  remember: Boolean(props.initialUsername)
})

const errors = reactive({
  username: false,
  password: false
})

const usernameTip = ref('请输入调查员编号')
const passwordTip = ref('密钥不能少于 6 位')
const serverError = ref('')
const showForgot = ref(false)
const usernameInput = ref(null)
const showPassword = ref(false)
const loading = ref(false)

onMounted(() => {
  if (!form.username) usernameInput.value?.focus()
})

function clearError(key) {
  errors[key] = false
  serverError.value = ''
}

function validate() {
  errors.username = !form.username
  usernameTip.value = errors.username ? '请输入调查员编号' : ''

  errors.password = form.password.length < 6
  passwordTip.value = errors.password ? '密钥不能少于 6 位' : ''

  return !errors.username && !errors.password
}

async function handleSubmit() {
  if (!validate()) return

  serverError.value = ''
  loading.value = true
  try {
    const res = await login({
      username: form.username,
      password: form.password,
      remember: form.remember
    })

    if (form.remember) localStorage.setItem(REMEMBER_KEY, form.username)
    else localStorage.removeItem(REMEMBER_KEY)

    showToast(`接入成功，欢迎调查员 ${res.username}`)
    emit('success', res)
  } catch (err) {
    const message = err.message || '接入失败，请稍后重试'
    // 行内提示 + toast 双保险：toast 一闪而过，错误原因留在表单里
    serverError.value = message
    showToast(message)
  } finally {
    loading.value = false
  }
}
</script>

<style scoped>
.form-side {
  position: relative;
  padding: 56px 52px;
  display: flex;
  flex-direction: column;
  justify-content: center;
  background: #141417;
}

.form-head h2 {
  font-size: 26px;
  font-weight: 700;
  letter-spacing: 4px;
  color: var(--p-text);
}

.form-head p {
  margin-top: 8px;
  font-size: 13px;
  color: var(--p-text-soft);
  letter-spacing: 1px;
}

/* 标题下的短横线：朴素点缀 */
.form-head::after {
  content: "";
  display: block;
  width: 40px;
  height: 2px;
  margin-top: 14px;
  background: var(--p-accent);
}

form {
  margin-top: 30px;
}

.field {
  margin-bottom: 18px;
}

.field label {
  display: block;
  font-size: 13px;
  font-weight: 500;
  margin-bottom: 8px;
  color: var(--p-text-soft);
  letter-spacing: 1px;
}

.input-box {
  position: relative;
}

.input-box > svg {
  position: absolute;
  left: 13px;
  top: 50%;
  transform: translateY(-50%);
  width: 18px;
  height: 18px;
  color: var(--p-text-dim);
  pointer-events: none;
  z-index: 1;
}

.input-box input {
  width: 100%;
  height: 46px;
  padding: 0 44px 0 42px;
  border: 1px solid var(--p-line);
  border-radius: 7px;
  font-size: 14px;
  font-family: inherit;
  color: var(--p-text);
  background: var(--p-input);
  transition: border-color .18s, background .18s;
  outline: none;
}

.input-box input::placeholder {
  color: var(--p-text-dim);
}

.input-box input:focus {
  border-color: var(--p-accent);
  background: #0c0c0e;
}

.field.error .input-box input {
  border-color: var(--danger);
}

.toggle-eye {
  position: absolute;
  right: 8px;
  top: 50%;
  transform: translateY(-50%);
  width: 32px;
  height: 32px;
  border: 0;
  background: none;
  cursor: pointer;
  color: var(--p-text-dim);
  display: grid;
  place-items: center;
  border-radius: 6px;
  z-index: 1;
}

.toggle-eye:hover {
  color: var(--p-text);
  background: rgba(255, 255, 255, .06);
}

.toggle-eye svg {
  width: 17px;
  height: 17px;
}

.err-tip {
  display: none;
  margin-top: 6px;
  font-size: 12px;
  color: var(--danger);
}

.field.error .err-tip {
  display: block;
}

/* 服务端返回的错误：行内常驻，避免 toast 消失后用户不知道哪里错了 */
.server-error {
  display: flex;
  align-items: center;
  gap: 8px;
  margin: -4px 0 14px;
  padding: 9px 12px;
  border: 1px solid rgba(224, 82, 96, .4);
  border-radius: 7px;
  background: rgba(168, 38, 58, .12);
  color: var(--danger);
  font-size: 12px;
  line-height: 1.5;
}

.server-error svg {
  width: 15px;
  height: 15px;
  flex-shrink: 0;
}

/* 「密钥遗失」展开说明：没有重置接口时，把可用出路讲清楚 */
.forgot-panel {
  margin: -4px 0 14px;
  padding: 12px 14px;
  border: 1px solid var(--p-line);
  border-radius: 7px;
  background: rgba(255, 255, 255, .03);
  font-size: 12px;
  line-height: 1.8;
  color: var(--p-text-soft);
}

.forgot-panel p {
  margin: 0;
}

.forgot-panel b {
  color: var(--p-accent-soft);
  font-weight: 600;
}

.forgot-panel button {
  margin-top: 6px;
  padding: 2px 0;
  border: 0;
  border-bottom: 1px dashed var(--p-accent-soft);
  background: none;
  color: var(--p-accent-soft);
  font: inherit;
  cursor: pointer;
}

.row-between {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin: 4px 0 22px;
  font-size: 13px;
}

.remember {
  display: flex;
  align-items: center;
  gap: 7px;
  cursor: pointer;
  color: var(--p-text-soft);
  user-select: none;
}

.remember input {
  width: 15px;
  height: 15px;
  accent-color: var(--p-accent);
  cursor: pointer;
}

.forgot {
  color: var(--p-text-soft);
  text-decoration: none;
  font-weight: 500;
}

.forgot:hover {
  text-decoration: underline;
}

.btn {
  width: 100%;
  height: 46px;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 10px;
  border: 1px solid var(--p-accent);
  border-radius: 7px;
  cursor: pointer;
  background: var(--p-accent);
  color: #fff;
  font-size: 15px;
  font-weight: 600;
  font-family: inherit;
  letter-spacing: 4px;
  transition: background .18s, opacity .2s;
}

.btn:hover {
  background: var(--p-accent-hover);
  border-color: var(--p-accent-hover);
}

.btn:active {
  opacity: .9;
}

.btn.loading {
  opacity: .75;
  pointer-events: none;
}

.spinner {
  width: 14px;
  height: 14px;
  border: 2px solid rgba(255, 255, 255, .45);
  border-top-color: transparent;
  border-radius: 50%;
  animation: spin .7s linear infinite;
}

@keyframes spin {
  to { transform: rotate(360deg); }
}

@media (prefers-reduced-motion: reduce) {
  .spinner { animation-duration: 1.8s; }
}

.signup {
  margin-top: 24px;
  text-align: center;
  font-size: 13px;
  color: var(--p-text-soft);
}

.signup a {
  color: var(--p-accent-soft);
  text-decoration: none;
  font-weight: 600;
}

.signup a:hover {
  text-decoration: underline;
}

@media (max-width: 780px) {
  .form-side {
    padding: 36px 32px 40px;
  }
}
</style>
