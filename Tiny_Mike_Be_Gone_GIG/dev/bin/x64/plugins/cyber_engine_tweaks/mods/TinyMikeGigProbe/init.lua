-- Tiny Mike Be Gone (GIG) / development-only CET probe 0.5.1
-- No vanilla facts are written. No vanilla entity is destroyed.
local M = {}
local seat = { x = -1436.340454, y = 1014.116760, z = 16.549995 }
local facts = { "sts_wat_kab_01_done", "sts_wat_kab_01_finished" }
local last, armed, elapsed = {}, false, 0
-- Main entrance geometry from the author's in-game inspector and player samples.
-- This is a local crossing diagnostic only, not a club membership detector.
local door = { x = -1458.489, y = 1025.615, z = 16.896 }
local axisX, axisY = 0.0900, 0.99594 -- normalized inside -> outside XY
local previous, side, doorElapsed = nil, nil, 0
local template, spawnID, appearance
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
local function doorway(p)
  local dx, dy = p.x-door.x, p.y-door.y
  return dx*axisX+dy*axisY, -dx*axisY+dy*axisX, p.z-door.z
end
local function resetDoor()
  previous, side = nil, nil
end
local function sampleDoor(p)
  local along, across, height = doorway(p)
  if math.abs(along)>4.5 or math.abs(across)>2.0 or math.abs(height)>1.5 then
    resetDoor()
    return
  end
  if previous then
    local step = math.sqrt((p.x-previous.x)^2+(p.y-previous.y)^2+(p.z-previous.z)^2)
    if step>3.0 then resetDoor() end
  end
  previous = {x=p.x,y=p.y,z=p.z}
  local nextSide = along < -0.5 and "INSIDE" or (along > 0.5 and "OUTSIDE" or nil)
  if not nextSide then return end
  if side and side ~= nextSide then
    log("DOOR candidate " .. side .. " -> " .. nextSide .. " xyz=" .. xyz(p))
  elseif not side then
    log("DOOR baseline " .. nextSide .. " xyz=" .. xyz(p))
  end
  side = nextSide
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
    local along, across, height = doorway(p)
    log(string.format("DOOR geometry along=%.3f across=%.3f height=%.3f",along,across,height))
    snapshot(true)
  end)
end
local hubCache, activeHub, selectedIndex, lastHubSignature = {}, nil, nil, nil
local function resetDialogue()
  hubCache, activeHub, selectedIndex, lastHubSignature = {}, nil, nil, nil
end
local function nearMike()
  if not armed then return false end
  local p = Game.GetPlayer()
  return p and distance(p:GetWorldPosition()) <= 5
end
local function readHubs(data)
  if not nearMike() then return end
  local hubs, signature, cache = data.choiceHubs, {}, {}
  for _, hub in ipairs(hubs) do
    local id = tostring(hub.id)
    local title = tostring(hub.title)
    local choices = {}
    local line = "HUB id=" .. id .. " title=" .. title
    for i, choice in ipairs(hub.choices) do
      choices[i] = tostring(choice.localizedName)
      line = line .. " [" .. tostring(i-1) .. "] " .. choices[i]
    end
    signature[#signature+1] = line
    cache[id] = {title=title, choices=choices}
  end
  hubCache = cache
  local key = table.concat(signature, "\n")
  if key ~= lastHubSignature then
    lastHubSignature = key
    if #signature == 0 then log("HUBS empty") end
    for _, line in ipairs(signature) do log(line) end
  end
end
local function observeSafe(class, method, callback)
  attempt(class .. "." .. method .. " registration", function()
    Observe(class, method, function(...)
      if not armed then return end
      local ok, err = pcall(callback, ...)
      if not ok then
        local message = class .. "." .. method .. ": " .. tostring(err)
        -- Suppress repeated identical callback failures.
        M._errors = M._errors or {}
        if not M._errors[message] then M._errors[message] = true; log("ERROR " .. message) end
      end
    end)
    log("Observer registration requested: " .. class .. "." .. method)
  end)
end
function M.start()
  last, elapsed, armed, doorElapsed = {}, 0, true, 0
  resetDoor()
  resetDialogue()
  M._errors = {}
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
    appearance = nil
    log("Captured vanilla shard template=" .. tostring(template))
    log("Original itemTDBID=" .. tostring(t.itemTDBID))
  end)
end
-- Explicit resource path from Asset Browser; no uncollected shard needed.
function M.setShardTemplate(path, app)
  attempt("setShardTemplate", function()
    assert(not spawnID, "Clean up previous probe first")
    assert(type(path) == "string" and path:lower():match("shard_case_container%.ent$"), "Copy exact shard_case_container.ent depot path")
    assert(app == nil or type(app) == "string", "Appearance must be a string")
    template, appearance = path, app
    log("Selected template=" .. path .. " appearance=" .. tostring(app))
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
    if appearance and appearance ~= "" then spec.appearanceName = CName.new(appearance) end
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
-- Explicit disposable-save test. Never touches a vanilla world container.
function M.populate(recordName)
  attempt("populate", function()
    recordName = recordName or "Items.generic_silly_crime_novel_shard"
    assert(spawnID, "Spawn a probe first")
    local e = system():GetEntity(spawnID)
    assert(e and e:IsA("ShardCaseContainer"), "Managed shard not resolved")
    local id = TweakDBID.new(recordName)
    local rec = TweakDB:GetRecord(id)
    assert(rec and rec:ItemType():Type().value == "Gen_Readable", "Not a valid readable item record")
    local item = ItemID.FromTDBID(id)
    local ts = Game.GetTransactionSystem()
    local function step(label, f)
      attempt(label, function() local value = f(); log(label .. "=" .. tostring(value)) end)
    end
    step("before empty", function() return e:IsEmpty() end)
    step("before logic", function() return e:IsLogicReady() end)
    step("before loot initialized", function() return e.wasLootInitalized end)
    step("mesh", function() return e.shardMesh end)
    step("assign itemTDBID", function() e.itemTDBID = id; return e.itemTDBID end)
    -- Avoid duplicate item insertion if the first test is repeated.
    step("inventory fill", function()
      if ts:GetItemQuantity(e, item) == 0 then ts:GiveItem(e, item, 1) end
      return ts:GetItemQuantity(e, item)
    end)
    step("EvaluateLootQuality", function() return e:EvaluateLootQuality() end)
    step("RefereshInteraction", function() return e:RefereshInteraction(player(), true) end)
    step("after empty", function() return e:IsEmpty() end)
    step("after logic", function() return e:IsLogicReady() end)
    step("after loot initialized", function() return e.wasLootInitalized end)
    step("HUD eligibility", function() return e:ShouldRegisterToHUD() end)
    step("already read", function() return e:IsShardRead() end)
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
  log("0.5.1 loaded; use GetMod('TinyMikeGigProbe').start()")
  -- Read only. These are diagnostic candidates; no input is consumed or overridden.
  observeSafe("InteractionUIBase", "UpdateDialogsData", function(_, data)
    readHubs(data)
  end)
  observeSafe("InteractionUIBase", "OnDialogsData", function(_, value)
    if not nearMike() then return end
    -- In CET builds exposing FromVariant, the blackboard callback can be decoded too.
    if type(FromVariant) == "function" then
      local data = FromVariant(value)
      if data then readHubs(data) end
    end
    snapshot(false)
  end)
  observeSafe("InteractionUIBase", "OnDialogsActivateHub", function(_, id)
    if not nearMike() then return end
    local key = tostring(id)
    if activeHub ~= key then log("ACTIVE HUB " .. key) end
    activeHub = key
  end)
  observeSafe("InteractionUIBase", "OnDialogsSelectIndex", function(_, index)
    if not nearMike() then return end
    selectedIndex = tonumber(index)
  end)
  observeSafe("PlayerPuppet", "OnAction", function(_, action)
    if not nearMike() then return end
    local name = Game.NameToString(action:GetName(action))
    if name ~= "ChoiceApply" or action:GetType(action).value ~= "BUTTON_PRESSED" then return end
    local hub = activeHub and hubCache[activeHub]
    local choice = hub and selectedIndex and hub.choices[selectedIndex+1]
    log("CHOICE APPLY candidate hub=" .. tostring(activeHub) ..
      " index=" .. tostring(selectedIndex) .. " title=" .. tostring(hub and hub.title) ..
      " text=" .. tostring(choice))
    snapshot(true)
  end)
end)
registerForEvent("onUpdate", function(dt)
  if not armed then return end
  doorElapsed = doorElapsed + dt
  if doorElapsed >= 0.10 then
    doorElapsed = 0
    attempt("door sample", function()
      local p = Game.GetPlayer()
      if p then sampleDoor(p:GetWorldPosition()) else resetDoor() end
    end)
  end
  elapsed = elapsed + dt
  if elapsed < 1 then return end
  elapsed = 0
  attempt("poll", function()
    if Game.GetPlayer() then snapshot(false) end
  end)
end)
registerForEvent("onShutdown", function() armed = false end)
return M
