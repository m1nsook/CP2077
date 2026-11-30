-- Tiny Mike Be Gone (GIG) / development-only CET probe 0.1.0
-- No vanilla facts are written. No vanilla entity is destroyed.
local M = {}
local seat = { x = -1436.340454, y = 1014.116760, z = 16.549995 }
local facts = { "sts_wat_kab_01_done", "sts_wat_kab_01_finished" }
local last, armed, elapsed = {}, false, 0
local template, spawnID
local function log(s)
  s = "[TinyMikeGIG] " .. tostring(s)
  print(s)
  if spdlog and spdlog.info then spdlog.info(s) end
end
local function attempt(label, f)
  local ok, result = pcall(f)
  if not ok then log(label .. " ERROR: " .. tostring(result)); return nil end
  return result
end
local function xyz(p)
  return string.format("%.6f %.6f %.6f", p.x, p.y, p.z)
end
local function distance(p)
  return math.sqrt((p.x-seat.x)^2 + (p.y-seat.y)^2 + (p.z-seat.z)^2)
end
local function player()
  local p = Game.GetPlayer()
  if not p then error("No active player; load a save first") end
  return p
end
local function system()
  local s = Game.GetDynamicEntitySystem()
  if not s or not s:IsReady() then error("Codeware DynamicEntitySystem not ready") end
  return s
end
local function snapshot(force)
  local qs = Game.GetQuestsSystem()
  if not qs then return end
  for _, name in ipairs(facts) do
    local v = qs:GetFactStr(name)
    if force or last[name] ~= v then
      log("FACT " .. name .. " " .. tostring(last[name]) .. " -> " .. tostring(v))
      last[name] = v
    end
  end
end
function M.watchFact(name)
  assert(type(name) == "string" and name ~= "", "Provide a fact name")
  for _, old in ipairs(facts) do if old == name then return end end
  facts[#facts+1] = name
  attempt("fact snapshot", function() snapshot(true) end)
end
function M.mark(label)
  attempt("mark", function()
    local p = player():GetWorldPosition()
    log("MARK " .. tostring(label or "position") .. " xyz=" .. xyz(p)
      .. string.format(" seatDistance=%.3f", distance(p)))
    snapshot(true)
  end)
end
function M.start()
  last, elapsed, armed = {}, 0, true
  M.mark("START")
  attempt("Codeware", function() log("Codeware ready=" .. tostring(system():IsReady())) end)
end
function M.stop()
  M.mark("STOP")
  armed = false
end
local function target()
  local t = Game.GetTargetingSystem():GetLookAtObject(player(), false, false)
  if not t then error("No target; aim at the object before opening CET") end
  return t
end
function M.inspect()
  attempt("inspect", function()
    local t = target()
    log("TARGET " .. tostring(t) .. " xyz=" .. xyz(t:GetWorldPosition()))
    attempt("record", function() log("record=" .. tostring(t:GetRecordID())) end)
    attempt("template", function() log("template=" .. tostring(t:GetTemplatePath())) end)
    attempt("shard", function()
      if t:IsA("ShardCaseContainer") then log("itemTDBID=" .. tostring(t.itemTDBID)) end
    end)
  end)
end
function M.captureShard()
  attempt("captureShard", function()
    local t = target()
    if not t:IsA("ShardCaseContainer") then error("Target is not a ShardCaseContainer") end
    template = t:GetTemplatePath()
    log("Captured vanilla shard template=" .. tostring(template))
    log("Original itemTDBID=" .. tostring(t.itemTDBID))
  end)
end
-- Explicit opt-in; use only on a disposable save, never save during this test.
-- Captured template is used as-is (no guessed resource paths).
function M.spawn(x,y,z)
  attempt("spawn", function()
    if not template then error("Capture a vanilla shard first") end
    if spawnID then error("Clean up the previous probe first") end
    assert(type(x)=="number" and type(y)=="number" and type(z)=="number", "Provide XYZ")
    local p = player()
    local pos = Vector4.new(x,y,z,1)
    local current = p:GetWorldPosition()
    local d = math.sqrt((x-current.x)^2+(y-current.y)^2+(z-current.z)^2)
    assert(d <= 8, "Probe must be within 8m of V")
    local spec = NewObject("DynamicEntitySpec")
    spec.templatePath = template
    spec.position = pos
    spec.orientation = p:GetWorldOrientation()
    spec.persistSpawn = false
    spec.persistState = false
    spec.alwaysSpawned = false
    spec.spawnInView = true
    spec.active = true
    spawnID = system():CreateEntity(spec)
    log("Spawn requested id=" .. tostring(spawnID) .. " xyz=" .. xyz(pos))
  end)
end
function M.status()
  attempt("status", function()
    if not spawnID then log("No probe requested"); return end
    local s = system()
    log("managed=" .. tostring(s:IsManaged(spawnID)) .. " spawned=" .. tostring(s:IsSpawned(spawnID)))
    local e = s:GetEntity(spawnID)
    if e then
      log("entity=" .. tostring(e) .. " xyz=" .. xyz(e:GetWorldPosition()))
      if e:IsA("ShardCaseContainer") then log("spawned itemTDBID=" .. tostring(e.itemTDBID)) end
    end
  end)
end
function M.cleanup()
  attempt("cleanup", function()
    if not spawnID then return end
    local s = system()
    if s:IsManaged(spawnID) and not s:DeleteEntity(spawnID) then error("DeleteEntity failed") end
    spawnID = nil
    log("Probe cleaned up")
  end)
end
registerForEvent("onInit", function()
  log("0.1.0 loaded; use GetMod('TinyMikeGigProbe').start()")
  attempt("dialogue observer", function()
    Observe("InteractionUIBase", "OnDialogsData", function()
      if not armed then return end
      attempt("dialogue event", function()
        local p = Game.GetPlayer()
        if p and distance(p:GetWorldPosition()) <= 10 then
          log("DIALOG UI update near seat (not proof of conversation completion)")
          snapshot(false)
        end
      end)
    end)
    log("Dialogue observer registration requested")
  end)
end)
registerForEvent("onUpdate", function(dt)
  if not armed then return end
  elapsed = elapsed + dt
  if elapsed < 1 then return end
  elapsed = 0
  attempt("poll", function()
    if Game.GetPlayer() then snapshot(false) end
  end)
end)
registerForEvent("onShutdown", function() armed = false end)
return M
