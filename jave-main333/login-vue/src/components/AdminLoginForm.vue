<template>
  <main class="admin-login">
    <section class="login-card">
      <div class="card-head">
        <div class="crest" aria-hidden="true">
          <svg viewBox="0 0 48 48" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M8 42V17l16-10 16 10v25" />
            <path d="M15 42V23l9-6 9 6v19" opacity=".65" />
            <path d="M20 42V31h8v11" opacity=".45" />
          </svg>
        </div>
        <h1>档案管理台</h1>
        <p>诡秘收容局 · 档案管理登录</p>
      </div>

      <form novalidate :aria-busy="loading" @submit.prevent="handleSubmit">
        <div class="field" :class="{ error: errors.username }">
          <label for="admin-username">管理员账号</label>
          <div class="input-box">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
              <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2" />
              <circle cx="12" cy="7" r="4" />
            </svg>
            <input
              id="admin-username"
              ref="usernameInput"
              v-model.trim="form.username"
              type="text"
              placeholder="请输入管理员账号"
              autocomplete="username"
              :aria-invalid="errors.username"
              aria-describedby="admin-username-tip"
              @input="clearError('username')"
            >
          </div>
          <div id="admin-username-tip" class="err-tip">请输入管理员账号</div>
        </div>

        <div class="field" :class="{ error: errors.password }">
          <label for="admin-password">管理密钥</label>
          <div class="input-box">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
              <rect x="3" y="11" width="18" height="11" rx="2" />
              <path d="M7 11V7a5 5 0 0 1 10 0v4" />
            </svg>
            <input
              id="admin-password"
              v-model="form.password"
              :type="showPassword ? 'text' : 'password'"
              placeholder="请输入管理密钥"
              autocomplete="current-password"
              :aria-invalid="errors.password"
              aria-describedby="admin-password-tip"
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
          <div id="admin-password-tip" class="err-tip">请输入管理密钥</div>
        </div>

        <div v-if="serverError" class="server-error" role="alert">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <circle cx="12" cy="12" r="9" />
            <path d="M12 8v5M12 16.5v.01" />
          </svg>
          <span>{{ serverError }}</span>
        </div>

        <button type="submit" class="btn" :class="{ loading }" :disabled="loading">
          <span v-if="loading" class="spinner" aria-hidden="true"></span>
          {{ loading ? '核验中…' : '登 录' }}
        </button>
      </form>

      <p class="demo-note">初始管理员账号 <b>admin</b> / <b>123456</b></p>
      <p class="back"><a href="#" @click.prevent="emit('back')">← 返回终端</a></p>
    </section>
  </main>
</template>

<script setup>
import { reactive, ref, onMounted } from 'vue'
import { useToast } from '../composables/useToast'
import { adminLogin, setAdminToken } from '../api/admin'

const emit = defineEmits(['success', 'back'])
const { showToast } = useToast()

const form = reactive({ username: '', password: '' })
const errors = reactive({ username: false, password: false })
const usernameInput = ref(null)
const showPassword = ref(false)
const loading = ref(false)
const serverError = ref('')

onMounted(() => usernameInput.value?.focus())

function clearError(key) {
  errors[key] = false
  serverError.value = ''
}

function validate() {
  errors.username = !form.username
  errors.password = !form.password
  return !errors.username && !errors.password
}

async function handleSubmit() {
  if (!validate()) return
  serverError.value = ''
  loading.value = true
  try {
    const res = await adminLogin(form.username, form.password)
    setAdminToken(res.token)
    emit('success', res)
  } catch (err) {
    serverError.value = err.message || '登录失败'
    showToast(serverError.value)
  } finally {
    loading.value = false
  }
}
</script>

<style scoped>
.admin-login {
  min-height: 100vh;
  display: grid;
  place-items: center;
  padding: 24px;
}

.login-card {
  width: 100%;
  max-width: 420px;
  padding: 40px 38px 32px;
  border: 1px solid var(--p-line-strong);
  border-radius: 10px;
  background: var(--p-panel);
  box-shadow: 0 18px 50px rgba(0, 0, 0, .55);
}

.card-head {
  text-align: center;
  margin-bottom: 28px;
}

.crest {
  width: 52px;
  height: 52px;
  margin: 0 auto 14px;
  display: grid;
  place-items: center;
  border: 1px solid var(--p-line-strong);
  border-radius: 8px;
  background: #101013;
  color: var(--p-accent);
}

.crest svg { width: 26px; height: 26px; }

.card-head h1 {
  font-size: 26px;
  letter-spacing: 4px;
  color: var(--p-text);
}

.card-head p {
  margin-top: 8px;
  font-size: 12px;
  letter-spacing: 1px;
  color: var(--p-text-dim);
}

.field { margin-bottom: 16px; }

.field label {
  display: block;
  margin-bottom: 8px;
  font-size: 13px;
  color: var(--p-text-soft);
  letter-spacing: 1px;
}

.input-box { position: relative; }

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
  background: var(--p-input);
  color: var(--p-text);
  font: inherit;
  font-size: 14px;
  outline: none;
  transition: border-color .18s, background .18s;
}

.input-box input::placeholder { color: var(--p-text-dim); }

.input-box input:focus {
  border-color: var(--p-accent);
  background: #0c0c0e;
}

.field.error .input-box input {
  border-color: var(--danger);
}

.err-tip {
  display: none;
  margin-top: 6px;
  font-size: 12px;
  color: var(--danger);
}

.field.error .err-tip { display: block; }

.toggle-eye {
  position: absolute;
  right: 8px;
  top: 50%;
  transform: translateY(-50%);
  width: 32px;
  height: 32px;
  border: 0;
  border-radius: 6px;
  background: none;
  color: var(--p-text-dim);
  cursor: pointer;
  display: grid;
  place-items: center;
  z-index: 1;
}

.toggle-eye:hover { color: var(--p-text); background: rgba(255, 255, 255, .06); }
.toggle-eye svg { width: 17px; height: 17px; }

.server-error {
  display: flex;
  align-items: center;
  gap: 8px;
  margin: -2px 0 14px;
  padding: 9px 12px;
  border: 1px solid rgba(224, 82, 96, .4);
  border-radius: 7px;
  background: rgba(168, 38, 58, .12);
  color: var(--danger);
  font-size: 12px;
  line-height: 1.5;
}

.server-error svg { width: 15px; height: 15px; flex-shrink: 0; }

.btn {
  width: 100%;
  height: 46px;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 10px;
  margin-top: 6px;
  border: 1px solid var(--p-accent);
  border-radius: 7px;
  background: var(--p-accent);
  color: #fff;
  font: inherit;
  font-size: 15px;
  font-weight: 600;
  letter-spacing: 4px;
  cursor: pointer;
  transition: background .18s, opacity .2s;
}

.btn:hover { background: var(--p-accent-hover); border-color: var(--p-accent-hover); }
.btn:active { opacity: .9; }
.btn.loading { opacity: .75; pointer-events: none; }

.spinner {
  width: 14px;
  height: 14px;
  border: 2px solid rgba(255, 255, 255, .45);
  border-top-color: transparent;
  border-radius: 50%;
  animation: spin .7s linear infinite;
}

@keyframes spin { to { transform: rotate(360deg); } }

.demo-note {
  margin-top: 18px;
  text-align: center;
  font-size: 11px;
  color: var(--p-text-dim);
}

.demo-note b { color: var(--p-accent-soft); font-weight: 600; }

.back {
  margin-top: 14px;
  text-align: center;
  font-size: 12px;
}

.back a {
  color: var(--p-text-soft);
  text-decoration: none;
  border-bottom: 1px dashed var(--p-text-dim);
}

.back a:hover { color: var(--p-accent-soft); }

@media (prefers-reduced-motion: reduce) {
  .spinner { animation-duration: 1.8s; }
}
</style>
