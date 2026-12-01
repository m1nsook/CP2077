-- Development-only native journal test. No world edits, no vanilla facts.
-- Use a disposable save; native journal state persists in saves.
local M = {}
local contact = "contacts/m1_tinymike_gig_contact"
local thread = contact .. "/farewell"
local entries = {
  contact = {contact, "gameJournalContact"},
  thread = {thread, "gameJournalPhoneConversation"},
  opening = {thread .. "/opening", "gameJournalPhoneMessage"},
  reply = {thread .. "/reply_group", "gameJournalPhoneChoiceGroup"},
  choice = {thread .. "/reply_group/stay_safe", "gameJournalPhoneChoiceEntry"},
  closing = {thread .. "/closing", "gameJournalPhoneMessage"}
}
local order = {"contact","thread","opening","reply","choice","closing"}
local function log(s) print("[TinyMikeSMS] " .. tostring(s)) end
local function run(fn)
  local ok, err = pcall(fn)
  if not ok then log("ERROR " .. tostring(err)) end
end
local function resolve()
  assert(Game.GetPlayer(), "Load a test save")
  local j = Game.GetJournalManager()
  assert(j, "No journal manager")
  local result = {}
  for _, key in ipairs(order) do
    local spec = entries[key]
    local e = j:GetEntryByString(spec[1],spec[2])
    assert(e, "Missing journal entry " .. spec[1])
    result[key] = e
  end
  return j, result
end
local function state(j,e) return j:GetEntryState(e).value end
local function activate(j, all, key, notify)
  local before = state(j, all[key])
  if before ~= "Inactive" then log(key .. " already " .. tostring(before)); return end
  local s = entries[key]
  local ok = j:ChangeEntryState(s[1],s[2],gameJournalEntryState.Active,notify and JournalNotifyOption.Notify or JournalNotifyOption.DoNotNotify)
  assert(ok, "ChangeEntryState rejected: " .. key)
  log("Activated " .. key)
end
function M.status()
  run(function()
    local j, all = resolve()
    for _, key in ipairs(order) do log(key .. "=" .. tostring(state(j,all[key]))) end
  end)
end
function M.send()
  run(function()
    local j, all = resolve()
    activate(j,all,"contact",false)
    activate(j,all,"thread",false)
    activate(j,all,"opening",true)
    activate(j,all,"reply",false)
  end)
end
function M.finish()
  run(function()
    local j, all = resolve()
    assert(state(j,all.choice)=="Succeeded", "Reply not confirmed; inspect status")
    activate(j,all,"closing",true)
  end)
end
registerForEvent("onInit",function() log("Native SMS diagnostic loaded; GetMod('TinyMikeSMSProbe').status()") end)
return M
