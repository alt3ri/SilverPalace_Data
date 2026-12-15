local c_UMG_Common_DebugText = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

local function TryUnregister(owner, methodName, handle)
  if nil == handle then
    return true
  end
  if nil == owner then
    return false
  end
  local method = owner[methodName]
  if type(method) ~= "function" then
    return false
  end
  local ok, result = pcall(method, owner, handle)
  return ok and false ~= result
end

function c_UMG_Common_DebugText:OnInitialize()
  self.lastMapID = 0
end

function c_UMG_Common_DebugText:OnUnInitialize()
  local cleanupOk = true
  return cleanupOk
end

function c_UMG_Common_DebugText:OnShow()
end

function c_UMG_Common_DebugText:OnWorldStateChanged()
end

function c_UMG_Common_DebugText:UpdateWorldStateText()
end

function c_UMG_Common_DebugText:OnHidden()
end

function c_UMG_Common_DebugText:SetViewValue(mapID, location, time)
end

return c_UMG_Common_DebugText
