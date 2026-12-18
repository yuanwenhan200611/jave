/**
 * 《诡异复苏》业务接口封装 —— 对接 Spring Boot /api/gx/**
 * 六大模块：搜索 / 任务 / 诡物 / 档案 / 据点 / 状态
 */

async function request(url, { method = 'GET', body } = {}) {
  let res
  try {
    res = await fetch(url, {
      method,
      headers: body ? { 'Content-Type': 'application/json' } : undefined,
      body: body ? JSON.stringify(body) : undefined
    })
  } catch {
    throw new Error('网络异常，请确认后端服务已启动')
  }
  if (!res.ok) throw new Error(`服务器错误（${res.status}）`)
  const json = await res.json()
  if (json.code !== 200) throw new Error(json.msg || '请求失败')
  return json.data
}

// ==================== 搜索页 ====================
export function gxSearch({ username, keyword, category, sort } = {}) {
  const p = new URLSearchParams()
  if (username) p.set('username', username)
  if (keyword) p.set('keyword', keyword)
  if (category) p.set('category', category)
  if (sort) p.set('sort', sort)
  return request(`/api/gx/search?${p}`)
}
export function gxSearchCategories(username) {
  return request(`/api/gx/search/categories?username=${encodeURIComponent(username || '')}`)
}
export function gxSearchHistory(username, limit = 20) {
  return request(`/api/gx/search/history?username=${encodeURIComponent(username)}&limit=${limit}`)
}
export function gxClearSearchHistory(username, id) {
  const p = new URLSearchParams({ username })
  if (id) p.set('id', id)
  return request(`/api/gx/search/history?${p}`, { method: 'DELETE' })
}
export function gxCodexDetail(id) {
  return request(`/api/gx/codex/${id}`)
}

// ==================== 任务页 ====================
export function gxCommissions({ username, risk } = {}) {
  const p = new URLSearchParams()
  if (username) p.set('username', username)
  if (risk) p.set('risk', risk)
  return request(`/api/gx/commissions?${p}`)
}
export function gxRiskCounts() {
  return request('/api/gx/commission/risk-counts')
}
export function gxCommissionDetail(id) {
  return request(`/api/gx/commission/${id}`)
}
export function gxAcceptCommission(username, commissionId) {
  return request('/api/gx/commission/accept', { method: 'POST', body: { username, commissionId } })
}
export function gxFinishCommission(username, commissionId, outcome) {
  return request('/api/gx/commission/finish', { method: 'POST', body: { username, commissionId, outcome } })
}
export function gxCommissionHistory(username) {
  return request(`/api/gx/commission/history?username=${encodeURIComponent(username)}`)
}

// ==================== 诡物页 ====================
export function gxRelics(username) {
  return request(`/api/gx/relics?username=${encodeURIComponent(username)}`)
}
export function gxSwitchRelic(username, relicId) {
  return request('/api/gx/relic/switch', { method: 'POST', body: { username, relicId } })
}
export function gxStoreRelic(username, relicId, state) {
  return request('/api/gx/relic/store', { method: 'POST', body: { username, relicId, state } })
}
export function gxRelicDetail(username, id) {
  return request(`/api/gx/relic/${id}?username=${encodeURIComponent(username)}`)
}

// ==================== 驭诡页 ====================
export function gxTamed(username) {
  return request(`/api/gx/tamed?username=${encodeURIComponent(username)}`)
}
export function gxPuzzle(username) {
  return request(`/api/gx/tamed/puzzle?username=${encodeURIComponent(username)}`)
}
export function gxSealGhost(username, tamedId, state) {
  return request('/api/gx/tamed/seal', { method: 'POST', body: { username, tamedId, state } })
}
export function gxExertGhost(username, tamedId) {
  return request('/api/gx/tamed/exert', { method: 'POST', body: { username, tamedId } })
}

// ==================== 档案页 ====================
export function gxArchives({ username, category, flag } = {}) {
  const p = new URLSearchParams({ username })
  if (category) p.set('category', category)
  if (flag) p.set('flag', flag)
  return request(`/api/gx/archives?${p}`)
}
export function gxAddNote(data) {
  return request('/api/gx/archive/note', { method: 'POST', body: data })
}
export function gxMarkCodex(username, id, field, value) {
  return request('/api/gx/archive/mark', { method: 'POST', body: { username, id, field, value } })
}

// ==================== 据点页 ====================
export function gxBase(username) {
  return request(`/api/gx/base?username=${encodeURIComponent(username)}`)
}
export function gxBuySupply(username, supplyId, qty) {
  return request('/api/gx/base/buy', { method: 'POST', body: { username, supplyId, qty } })
}
export function gxToggleFacility(username, facilityId) {
  return request('/api/gx/base/facility', { method: 'POST', body: { username, facilityId } })
}
export function gxRest(username) {
  return request('/api/gx/base/rest', { method: 'POST', body: { username } })
}
export function gxUseSupply(username, inventoryId) {
  return request('/api/gx/base/use', { method: 'POST', body: { username, inventoryId } })
}

// ==================== 状态页 ====================
export function gxStatus(username, limit = 20) {
  return request(`/api/gx/status?username=${encodeURIComponent(username)}&limit=${limit}`)
}
export function gxUpdateNote(username, note) {
  return request('/api/gx/status/note', { method: 'POST', body: { username, note } })
}
export function gxUpdateSettings(username, sound, distortion) {
  return request('/api/gx/status/settings', { method: 'POST', body: { username, sound, distortion } })
}

// ==================== 副本引擎（鬼域探索）====================
export function gxDomainEnter(username, commissionId) {
  return request('/api/gx/domain/enter', { method: 'POST', body: { username, commissionId } })
}
export function gxDomainView(username, instanceId) {
  return request(`/api/gx/domain/view?username=${encodeURIComponent(username)}&instanceId=${instanceId}`)
}
export function gxDomainMove(username, instanceId, toScene) {
  return request('/api/gx/domain/move', { method: 'POST', body: { username, instanceId, toScene } })
}
export function gxDomainSearch(username, instanceId) {
  return request('/api/gx/domain/search', { method: 'POST', body: { username, instanceId } })
}
export function gxDomainDeduce(username, instanceId, choice) {
  return request('/api/gx/domain/deduce', { method: 'POST', body: { username, instanceId, choice } })
}
export function gxDomainRewind(username, instanceId) {
  return request('/api/gx/domain/rewind', { method: 'POST', body: { username, instanceId } })
}
export function gxDomainTrade(username, instanceId) {
  return request('/api/gx/domain/trade', { method: 'POST', body: { username, instanceId } })
}
export function gxDomainContain(username, instanceId) {
  return request('/api/gx/domain/contain', { method: 'POST', body: { username, instanceId } })
}
export function gxDomainTame(username, instanceId, assistIds = []) {
  return request('/api/gx/domain/tame', { method: 'POST', body: { username, instanceId, assistIds } })
}
export function gxDomainEvacuate(username, instanceId) {
  return request('/api/gx/domain/evacuate', { method: 'POST', body: { username, instanceId } })
}
export function gxDomainSurrender(username, instanceId) {
  return request('/api/gx/domain/surrender', { method: 'POST', body: { username, instanceId } })
}
export function gxDomainHistory(username) {
  return request(`/api/gx/domain/history?username=${encodeURIComponent(username)}`)
}

// ==================== 探索鬼域页 ====================
export function gxRealms(username) {
  return request(`/api/gx/realms?username=${encodeURIComponent(username)}`)
}
export function gxPawnRequest(username, wishCode) {
  return request('/api/gx/pawn/request', { method: 'POST', body: { username, wishCode } })
}
export function gxPawnSettle(username, tradeId, complete) {
  return request('/api/gx/pawn/settle', { method: 'POST', body: { username, tradeId, complete } })
}
