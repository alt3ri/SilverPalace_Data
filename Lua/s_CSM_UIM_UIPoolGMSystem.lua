local s_CSM_UIM_UIPoolGMSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local REFLECTION_UNAVAILABLE = "reflection unavailable, need C++ expose"

function s_CSM_UIM_UIPoolGMSystem:OnConstruct(waitingList)
end

function s_CSM_UIM_UIPoolGMSystem:OnInitialize(waitingList)
end

function s_CSM_UIM_UIPoolGMSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_UIM_UIPoolGMSystem:OnActive()
end

function s_CSM_UIM_UIPoolGMSystem:OnClear(waitingList)
end

function s_CSM_UIM_UIPoolGMSystem:OnUnInitialize()
end

function s_CSM_UIM_UIPoolGMSystem:TrimString(s)
  local result = tostring(s or ""):gsub("^%s+", "")
  result = result:gsub("%s+$", "")
  return result
end

function s_CSM_UIM_UIPoolGMSystem:SetPoolInfoDisplay(text)
  local content = text or "None"
  if not self.UIPoolInfo then
    self.UIPoolInfo = {
      "UIPool",
      "PoolInfo : ",
      content
    }
  else
    self.UIPoolInfo[3] = content
  end
  _SP.Logger.Log(content)
end

function s_CSM_UIM_UIPoolGMSystem:GetWidgetPoolManager()
  local uiManager = _SP.UIManager and _SP.UIManager.UIManager
  if not uiManager then
    return nil, "UIManager is nil"
  end
  local mgr = uiManager.WidgetPoolV2Manager
  if not mgr then
    return nil, "WidgetPoolV2Manager is nil"
  end
  return mgr, nil
end

function s_CSM_UIM_UIPoolGMSystem:SafeGetMember(obj, name)
  if nil == obj or nil == name then
    return nil
  end
  local ok, value = pcall(function()
    return obj[name]
  end)
  if ok then
    return value
  end
  return nil
end

function s_CSM_UIM_UIPoolGMSystem:ContainerNum(container)
  if nil == container then
    return 0
  end
  local okNum, num = pcall(function()
    return container:Num()
  end)
  if okNum and type(num) == "number" then
    return num
  end
  local okLen, len = pcall(function()
    return container:Length()
  end)
  if okLen and type(len) == "number" then
    return len
  end
  local numField = self:SafeGetMember(container, "Num")
  if type(numField) == "number" then
    return numField
  end
  local lenField = self:SafeGetMember(container, "Length")
  if type(lenField) == "number" then
    return lenField
  end
  return nil
end

function s_CSM_UIM_UIPoolGMSystem:ForEachTMap(tmap, fn)
  if nil == tmap then
    return false
  end
  local toTable = self:SafeGetMember(tmap, "ToTable")
  if type(toTable) == "function" then
    local ok, tbl = pcall(function()
      return tmap:ToTable()
    end)
    if ok and type(tbl) == "table" then
      for k, v in pairs(tbl) do
        fn(k, v)
      end
      return true
    end
  end
  local keysFn = self:SafeGetMember(tmap, "Keys")
  if type(keysFn) == "function" then
    local iterOk = pcall(function()
      local keys = tmap:Keys()
      if nil == keys then
        error("Keys returned nil")
      end
      local n = self:ContainerNum(keys)
      if nil == n then
        error("ContainerNum returned nil")
      end
      for i = 1, n do
        local key = keys:Get(i)
        local value = tmap:Find(key)
        fn(key, value)
      end
    end)
    return iterOk
  end
  return false
end

function s_CSM_UIM_UIPoolGMSystem:CountMapEntries(tmap)
  if nil == tmap then
    return nil
  end
  local count = 0
  local ok = self:ForEachTMap(tmap, function()
    count = count + 1
  end)
  if not ok then
    return nil
  end
  return count
end

function s_CSM_UIM_UIPoolGMSystem:FormatPathPoolLine(path, state)
  local freeNum = self:ContainerNum(state and state.FreeList) or 0
  local usingNum = self:ContainerNum(state and state.UsingList) or 0
  local pending = state and state.PendingEnsureCount or 0
  return string.format("[Path] Free=%d Using=%d Pending=%d Path=%s", freeNum, usingNum, pending, tostring(path))
end

function s_CSM_UIM_UIPoolGMSystem:FormatHandlePoolLine(handleID, hs)
  local pool = hs and hs.Pool
  local freeNum = self:ContainerNum(pool and pool.FreeList) or 0
  local usingNum = self:ContainerNum(pool and pool.UsingList) or 0
  local pending = pool and pool.PendingEnsureCount or 0
  local assetPath = hs and hs.AssetPath or ""
  local bInit = tostring(hs and hs.bInitialized)
  local bNotify = tostring(hs and hs.bNotifyExpansionFinish)
  return string.format("[Handle] ID=%s Free=%d Using=%d Pending=%d Init=%s ExpandingNotify=%s Path=%s", tostring(handleID), freeNum, usingNum, pending, bInit, bNotify, tostring(assetPath))
end

function s_CSM_UIM_UIPoolGMSystem:BuildPathPoolsSection(mgr)
  local pathPools = mgr.PathPools
  if nil == pathPools then
    return nil, REFLECTION_UNAVAILABLE
  end
  local lines = {}
  local ok = self:ForEachTMap(pathPools, function(path, state)
    lines[#lines + 1] = self:FormatPathPoolLine(path, state)
  end)
  if not ok then
    return nil, REFLECTION_UNAVAILABLE
  end
  table.sort(lines)
  local header = string.format("==== PathPools count=%d ====", #lines)
  if 0 == #lines then
    return header .. [[

(empty)]]
  end
  return header .. "\n" .. table.concat(lines, "\n")
end

function s_CSM_UIM_UIPoolGMSystem:BuildHandlePoolsSection(mgr)
  local handlePools = mgr.HandlePools
  if nil == handlePools then
    return nil, REFLECTION_UNAVAILABLE
  end
  local rows = {}
  local ok = self:ForEachTMap(handlePools, function(handleID, hs)
    rows[#rows + 1] = {
      id = tonumber(handleID) or handleID,
      line = self:FormatHandlePoolLine(handleID, hs)
    }
  end)
  if not ok then
    return nil, REFLECTION_UNAVAILABLE
  end
  table.sort(rows, function(a, b)
    local na, nb = tonumber(a.id), tonumber(b.id)
    if na and nb then
      return na < nb
    end
    return tostring(a.id) < tostring(b.id)
  end)
  local lines = {}
  for i = 1, #rows do
    lines[i] = rows[i].line
  end
  local header = string.format("==== HandlePools count=%d ====", #lines)
  if 0 == #lines then
    return header .. [[

(empty)]]
  end
  return header .. "\n" .. table.concat(lines, "\n")
end

function s_CSM_UIM_UIPoolGMSystem:InitGMDebugPanel()
  self.UIPoolInfo = {
    "UIPool",
    "PoolInfo : ",
    "None"
  }
end

function s_CSM_UIM_UIPoolGMSystem:OpenUIPoolV2Test()
  _SP.ModuleManager:StartSwitchSubModuleGroup({
    "UIPoolV2Test"
  }, {})
  self:SetPoolInfoDisplay("StartSwitchSubModuleGroup UIPoolV2Test")
end

function s_CSM_UIM_UIPoolGMSystem:ShowAllPathPoolInfo()
  local mgr, err = self:GetWidgetPoolManager()
  if not mgr then
    self:SetPoolInfoDisplay(err)
    return
  end
  local section, sectionErr = self:BuildPathPoolsSection(mgr)
  self:SetPoolInfoDisplay(section or sectionErr)
end

function s_CSM_UIM_UIPoolGMSystem:ShowAllHandlePoolInfo()
  local mgr, err = self:GetWidgetPoolManager()
  if not mgr then
    self:SetPoolInfoDisplay(err)
    return
  end
  local section, sectionErr = self:BuildHandlePoolsSection(mgr)
  self:SetPoolInfoDisplay(section or sectionErr)
end

function s_CSM_UIM_UIPoolGMSystem:ShowAllPoolInfo()
  local mgr, err = self:GetWidgetPoolManager()
  if not mgr then
    self:SetPoolInfoDisplay(err)
    return
  end
  local pathSection, pathErr = self:BuildPathPoolsSection(mgr)
  if not pathSection then
    self:SetPoolInfoDisplay(pathErr)
    return
  end
  local handleSection, handleErr = self:BuildHandlePoolsSection(mgr)
  if not handleSection then
    self:SetPoolInfoDisplay(handleErr)
    return
  end
  self:SetPoolInfoDisplay(pathSection .. "\n" .. handleSection)
end

function s_CSM_UIM_UIPoolGMSystem:TMapKeyMatches(k, key)
  if k == key then
    return true
  end
  local nk, nkey = tonumber(k), tonumber(key)
  if nk and nkey then
    return nk == nkey
  end
  return tostring(k) == tostring(key)
end

function s_CSM_UIM_UIPoolGMSystem:FindTMapValue(tmap, key)
  if nil == tmap then
    return nil, REFLECTION_UNAVAILABLE
  end
  local foundValue
  local found = false
  local scanOk = self:ForEachTMap(tmap, function(k, v)
    if self:TMapKeyMatches(k, key) then
      foundValue = v
      found = true
    end
  end)
  if not scanOk then
    return nil, REFLECTION_UNAVAILABLE
  end
  if not found then
    return nil, nil
  end
  return foundValue, nil
end

function s_CSM_UIM_UIPoolGMSystem:GetBlueprintNameFromPath(path)
  local s = tostring(path or "")
  local name = s:match("([^/\\]+)$") or s
  return name:match("^([^%.]+)") or name
end

function s_CSM_UIM_UIPoolGMSystem:PathKeyMatchesQuery(poolPath, query)
  local q = self:TrimString(query)
  if "" == q then
    return false
  end
  local poolStr = tostring(poolPath or "")
  if poolStr == q then
    return true
  end
  local poolBp = self:GetBlueprintNameFromPath(poolStr)
  local queryBp = self:GetBlueprintNameFromPath(q)
  return poolBp == q or poolBp == queryBp
end

function s_CSM_UIM_UIPoolGMSystem:FindPathPoolsByBlueprintName(mgr, query)
  local pathPools = mgr.PathPools
  if nil == pathPools then
    return nil, REFLECTION_UNAVAILABLE
  end
  local matches = {}
  local ok = self:ForEachTMap(pathPools, function(path, state)
    if self:PathKeyMatchesQuery(path, query) then
      matches[#matches + 1] = {path = path, state = state}
    end
  end)
  if not ok then
    return nil, REFLECTION_UNAVAILABLE
  end
  return matches, nil
end

function s_CSM_UIM_UIPoolGMSystem:FindHandlePoolState(mgr, handleID)
  return self:FindTMapValue(mgr.HandlePools, handleID)
end

function s_CSM_UIM_UIPoolGMSystem:BuildLuaHandleSection(handleID)
  local handleMap = _SP.UIManager and _SP.UIManager.UIPoolHandleMap
  local handle = handleMap and handleMap[handleID]
  if not handle then
    return [[
==== Lua UIPoolV2Handle ====
Lua handle missing]]
  end
  local usingNum = 0
  if handle.UsingMap then
    for _ in pairs(handle.UsingMap) do
      usingNum = usingNum + 1
    end
  end
  local fallbackNum = 0
  if handle.PickFallbackSubModules then
    for _ in pairs(handle.PickFallbackSubModules) do
      fallbackNum = fallbackNum + 1
    end
  end
  local controllerPath = handle.ControllerPath
  if nil == controllerPath or "" == controllerPath then
    controllerPath = "nil"
  end
  local ownerName = "nil"
  if nil ~= handle.OwnerSubModule then
    local name = handle.OwnerSubModule.SubModuleName
    if nil ~= name and "" ~= name then
      ownerName = tostring(name)
    else
      ownerName = "unknown"
    end
  end
  return string.format([[
==== Lua UIPoolV2Handle ====
AssetPath=%s InitNum=%s Expanding=%s ControllerPath=%s
UsingMapCount=%d OwnerSubModule=%s CreateFinished=%s
PickFallbackSubModuleCount=%d]], tostring(handle.AssetPath), tostring(handle.InitNum), tostring(handle.bExpanding), tostring(controllerPath), usingNum, ownerName, tostring(handle.bCreateFinished), fallbackNum)
end

function s_CSM_UIM_UIPoolGMSystem:ShowPathPoolInfo(blueprintName)
  local query = self:TrimString(blueprintName)
  if "" == query then
    self:SetPoolInfoDisplay("Path pool not found: ")
    return
  end
  local mgr, err = self:GetWidgetPoolManager()
  if not mgr then
    self:SetPoolInfoDisplay(err)
    return
  end
  local matches, findErr = self:FindPathPoolsByBlueprintName(mgr, query)
  if findErr then
    self:SetPoolInfoDisplay(findErr)
    return
  end
  if nil == matches or 0 == #matches then
    self:SetPoolInfoDisplay(string.format("Path pool not found: %s", query))
    return
  end
  local lines = {}
  for i = 1, #matches do
    lines[#lines + 1] = self:FormatPathPoolLine(matches[i].path, matches[i].state)
  end
  self:SetPoolInfoDisplay(table.concat(lines, "\n"))
end

function s_CSM_UIM_UIPoolGMSystem:ShowHandlePoolInfo(handleIDInput)
  local id = tonumber(self:TrimString(handleIDInput))
  if not id then
    self:SetPoolInfoDisplay("invalid HandleID")
    return
  end
  local mgr, err = self:GetWidgetPoolManager()
  if not mgr then
    self:SetPoolInfoDisplay(err)
    return
  end
  local parts = {}
  local hs, findErr = self:FindHandlePoolState(mgr, id)
  if findErr then
    parts[#parts + 1] = findErr
  elseif nil == hs then
    parts[#parts + 1] = string.format("Handle pool not found: %d", id)
  else
    parts[#parts + 1] = self:FormatHandlePoolLine(id, hs)
  end
  parts[#parts + 1] = self:BuildLuaHandleSection(id)
  self:SetPoolInfoDisplay(table.concat(parts, "\n"))
end

return s_CSM_UIM_UIPoolGMSystem
