local SM_BW_SignInActivityUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_SignInActivityUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_SignInActivityUI/SMC_BW_SignInActivityUI"):New()
SM_BW_SignInActivityUI.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_SignInActivityUI/SL_BW_SignInActivityUI"):New()

function SM_BW_SignInActivityUI:OnConstruct(MainModuleConfig)
end

function SM_BW_SignInActivityUI:OnInitialize(MainModuleConfig)
  self.SignInActivityUISystem = self:GetSubModuleSystem("SignInActivityUI")
end

function SM_BW_SignInActivityUI:OnUnInitialize()
end

function SM_BW_SignInActivityUI:NeedAutoTickSystem()
  return true
end

function SM_BW_SignInActivityUI:GetSignInActivityUISystem()
  return self:GetSubModuleSystem("SignInActivityUI")
end

function SM_BW_SignInActivityUI:RegisterUpdateCountdownDelegate(LuaObject, Callback, ...)
  self:GetSignInActivityUISystem():RegisterUpdateCountdownDelegate(LuaObject, Callback, ...)
end

function SM_BW_SignInActivityUI:UnRegisterUpdateCountdownDelegate(BindID)
  self:GetSignInActivityUISystem():UnRegisterUpdateCountdownDelegate(BindID)
end

function SM_BW_SignInActivityUI:RegisterUpdateRedPointDelegate(LuaObject, Callback, ...)
  self:GetSignInActivityUISystem():RegisterUpdateRedPointDelegate(LuaObject, Callback, ...)
end

function SM_BW_SignInActivityUI:UnRegisterUpdateRedPointDelegate(BindID)
  self:GetSignInActivityUISystem():UnRegisterUpdateRedPointDelegate(BindID)
end

function SM_BW_SignInActivityUI:RegisterSignInActivityDataUpdateUIDelegate(LuaObject, Callback, ...)
  self:GetSignInActivityUISystem():RegisterSignInActivityDataUpdateUIDelegate(LuaObject, Callback, ...)
end

function SM_BW_SignInActivityUI:UnRegisterSignInActivityDataUpdateUIDelegate(BindID)
  self:GetSignInActivityUISystem():UnRegisterSignInActivityDataUpdateUIDelegate(BindID)
end

function SM_BW_SignInActivityUI:RegisterClaimSignInActivityRewardUIDelegate(LuaObject, Callback, ...)
  return self:GetSignInActivityUISystem():RegisterClaimSignInActivityRewardUIDelegate(LuaObject, Callback, ...)
end

function SM_BW_SignInActivityUI:UnRegisterClaimSignInActivityRewardUIDelegate(BindID)
  self:GetSignInActivityUISystem():UnRegisterClaimSignInActivityRewardUIDelegate(BindID)
end

function SM_BW_SignInActivityUI:GetDisplayCharacterData(ActivityID)
  self:GetSignInActivityUISystem():GetDisplayCharacterData(ActivityID)
end

function SM_BW_SignInActivityUI:HasRedPoint()
  return self:GetSignInActivityUISystem():HasRedPoint()
end

function SM_BW_SignInActivityUI:GetActivityWidgetName()
  local SignInActivityUISystem = self:GetSignInActivityUISystem()
  if SignInActivityUISystem then
    local CurrentWidgetName = SignInActivityUISystem:GetCurrentWidgetName()
    if not _SP.SPUtil.IsNullOrEmpty(CurrentWidgetName) then
      return CurrentWidgetName
    end
  end
  return self.SubModuleConfig.DefaultSignInWidgetName or ""
end

function SM_BW_SignInActivityUI:GetActivityWidgetLuaObject()
  local ActivityWidgetName = self:GetActivityWidgetName()
  local ViewModel = self:GetViewModel()
  if not ViewModel then
    return nil
  end
  return ViewModel:GetWidgetLuaObject(ActivityWidgetName)
end

function SM_BW_SignInActivityUI:SetActivityID(ActivityID, TaskID, PreparedActivityData)
  self:GetSignInActivityUISystem():SetActivityID(ActivityID, nil, PreparedActivityData)
end

function SM_BW_SignInActivityUI:GetActivityID()
  return self:GetSignInActivityUISystem():GetActivityID()
end

return SM_BW_SignInActivityUI
