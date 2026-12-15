local g_BattleGenericIDSystem = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
local MAX_TAG_DEPTH = 64

function g_BattleGenericIDSystem:OnInitialize()
  self.profileName = "g_BattleGenericIDSystem"
  self._DirectParent = {}
  self._LoadedRoots = {}
  self._bInited = true
end

function g_BattleGenericIDSystem:OnUnInitialize()
  self:_ClearTables()
  self._bInited = false
  UE.USPBattleGenericIDNetIndexLibrary.ResetManager()
end

function g_BattleGenericIDSystem:IsValid(idx)
  if not self._bInited then
    return false
  end
  return self._DirectParent[idx] ~= nil or self._LoadedRoots[idx] == true
end

function g_BattleGenericIDSystem:Count()
  if not self._bInited then
    return 0
  end
  local n = 0
  for _ in pairs(self._DirectParent) do
    n = n + 1
  end
  for _ in pairs(self._LoadedRoots) do
    n = n + 1
  end
  return n
end

function g_BattleGenericIDSystem:MatchesAncestor(childIdx, ancestorIdx)
  if childIdx == ancestorIdx and self:IsValid(childIdx) then
    return true
  end
  if not self._bInited then
    return false
  end
  local cur = childIdx
  local guard = 0
  while guard <= MAX_TAG_DEPTH do
    local p = self._DirectParent[cur]
    if nil == p then
      return false
    end
    if p == ancestorIdx then
      return true
    end
    cur = p
    guard = guard + 1
  end
  return false
end

function g_BattleGenericIDSystem:_ClearTables()
  self._DirectParent = {}
  self._LoadedRoots = {}
end

function g_BattleGenericIDSystem:LoadModule(moduleName)
  local key = tostring(moduleName)
  if not self._bInited then
    if _SP and _SP.Logger then
      _SP.Logger.LogWarn(string.format("[g_BattleGenericIDSystem] LoadModule('%s') \232\162\171\230\139\146\231\187\157\239\188\154\231\179\187\231\187\159\230\156\170\229\176\177\231\187\170(_bInited=false)", key))
    end
    return nil
  end
  local rows = UE.TArray(UE.FBGIDTagRow())
  local ok = UE.USPBattleGenericIDNetIndexLibrary.HotReloadModuleSubtreeInto(moduleName, rows)
  if not ok then
    if _SP and _SP.Logger then
      _SP.Logger.LogWarn(string.format("[g_BattleGenericIDSystem] LoadModule('%s') \229\164\177\232\180\165\239\188\136Manager \230\156\170\229\176\177\231\187\170 / .bgiddata \231\188\186\229\164\177\230\136\150\230\141\159\229\157\143\239\188\137", key))
    end
    return nil
  end
  local rootIdx
  for i = 1, rows:Num() do
    local anc = rows[i].Ancestors
    if anc and 0 == anc:Num() and rows[i].NetIndex >= 0 then
      rootIdx = rows[i].NetIndex
      break
    end
  end
  if nil ~= rootIdx then
    self:_RemoveSubtree(rootIdx)
  end
  local count = 0
  for i = 1, rows:Num() do
    local row = rows[i]
    local name = row.Name
    if type(name) == "userdata" and name.ToString then
      name = name:ToString()
    end
    local netIdx = row.NetIndex
    if name and "" ~= name and netIdx >= 0 then
      count = count + 1
      local ancArr = row.Ancestors
      local n = ancArr:Num()
      if n > 0 then
        self._DirectParent[netIdx] = ancArr:Get(1)
        for k = 1, n - 1 do
          self._DirectParent[ancArr:Get(k)] = ancArr:Get(k + 1)
        end
      else
        self._LoadedRoots[netIdx] = true
      end
    end
  end
  if _SP and _SP.Logger then
    _SP.Logger.Log(string.format("[g_BattleGenericIDSystem] LoadModule('%s') \230\136\144\229\138\159\239\188\140%d tags\239\188\140root=%s", key, count, tostring(rootIdx)))
  end
  return rootIdx
end

function g_BattleGenericIDSystem:UnLoadModule(rootIdx)
  if nil == rootIdx then
    return
  end
  UE.USPBattleGenericIDNetIndexLibrary.UnloadModuleSubtree(rootIdx)
  self:_RemoveSubtree(rootIdx)
  if _SP and _SP.Logger then
    _SP.Logger.Log(string.format("[g_BattleGenericIDSystem] UnloadModule root=%s", tostring(rootIdx)))
  end
end

function g_BattleGenericIDSystem:_RemoveSubtree(rootIdx)
  if nil == rootIdx then
    return
  end
  local toRemove = {
    [rootIdx] = true
  }
  for child in pairs(self._DirectParent) do
    local cur, guard = child, 0
    while nil ~= cur and guard <= MAX_TAG_DEPTH do
      if cur == rootIdx then
        toRemove[child] = true
        break
      end
      cur = self._DirectParent[cur]
      guard = guard + 1
    end
  end
  for idx in pairs(toRemove) do
    self._DirectParent[idx] = nil
    self._LoadedRoots[idx] = nil
  end
end

function g_BattleGenericIDSystem:StressLoadUnload(iterations, printEvery, moduleName)
  iterations = iterations or 1000
  printEvery = printEvery or 100
  moduleName = moduleName or "Battle"
  if not self._bInited then
    if _SP and _SP.Logger then
      _SP.Logger.LogWarn("[BGID-LeakTest] \231\179\187\231\187\159\230\156\170\229\176\177\231\187\170(_bInited=false)\226\128\148\226\128\148\232\175\183\229\156\168 PIE \230\136\152\230\150\151\230\128\129\227\128\129BGID \230\128\187\229\188\128\229\133\179\229\188\128\229\144\175\229\144\142\229\134\141\232\183\145\227\128\130")
    end
    return
  end
  
  local function dumpCpp()
    if _SP and _SP.CPPUtil and _SP.CPPUtil.ExecuteConsoleCommand then
      _SP.CPPUtil.ExecuteConsoleCommand("SPBattleGenericID.DumpMemory")
    end
  end
  
  collectgarbage("collect")
  local baseKB = collectgarbage("count")
  _SP.Logger.Log(string.format("[BGID-LeakTest] \229\188\128\229\167\139 module='%s' iterations=%d printEvery=%d | \229\159\186\231\186\191 Lua=%.1f KB, \233\149\156\229\131\143 tag=%d", moduleName, iterations, printEvery, baseKB, self:Count()))
  dumpCpp()
  local failCount = 0
  for i = 1, iterations do
    local root = self:LoadModule(moduleName)
    if root then
      self:UnLoadModule(root)
    else
      failCount = failCount + 1
    end
    if 0 == i % printEvery then
      collectgarbage("collect")
      local kb = collectgarbage("count")
      _SP.Logger.Log(string.format("[BGID-LeakTest] #%d/%d | Lua=%.1f KB (\206\148\229\159\186\231\186\191=%+.1f) | \233\149\156\229\131\143 tag=%d | \231\180\175\232\174\161load\229\164\177\232\180\165=%d", i, iterations, kb, kb - baseKB, self:Count(), failCount))
      dumpCpp()
    end
  end
  collectgarbage("collect")
  local endKB = collectgarbage("count")
  _SP.Logger.Log(string.format("[BGID-LeakTest] \231\187\147\230\157\159 | Lua=%.1f KB (\206\148\229\159\186\231\186\191=%+.1f) | \233\149\156\229\131\143 tag=%d | load\229\164\177\232\180\165=%d/%d", endKB, endKB - baseKB, self:Count(), failCount, iterations))
  _SP.Logger.Log("[BGID-LeakTest] \229\136\164\232\175\187\239\188\154\206\148\229\159\186\231\186\191 \230\140\129\229\185\179\226\137\136\230\151\160 Lua \230\179\132\230\188\143\239\188\155C++ \228\190\167\231\156\139\228\184\138\233\157\162\229\144\132\230\172\161 DumpMemory \230\152\175\229\144\166\229\141\149\232\176\131\229\162\158\233\149\191\227\128\130")
  dumpCpp()
  if failCount > 0 and _SP and _SP.Logger then
    _SP.Logger.LogWarn(string.format("[BGID-LeakTest] \230\156\137 %d \230\172\161 LoadModule('%s') \229\164\177\232\180\165\239\188\136Manager \230\156\170\229\176\177\231\187\170 / .bgiddata \231\188\186\229\164\177\230\136\150\230\141\159\229\157\143\239\188\137\239\188\140\233\135\135\230\160\183\229\144\171\228\185\137\229\143\151\229\189\177\229\147\141\227\128\130", failCount, moduleName))
  end
end

return g_BattleGenericIDSystem
