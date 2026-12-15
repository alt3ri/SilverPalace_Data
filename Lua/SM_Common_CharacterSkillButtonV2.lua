local SM_Common_CharacterSkillButtonV2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_CharacterSkillButtonV2.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillsButton/SMC_Common_CharacterSkillButtonV2"):New()
SM_Common_CharacterSkillButtonV2.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillsButton/SL_Common_CharacterSkillButtonV2"):New()

function SM_Common_CharacterSkillButtonV2:OnInitialize(MainModuleConfig)
  self.ProxyHandle = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.CharacterSkillButton,
    WidgetName = "UMG_SkillCharacter"
  })
end

function SM_Common_CharacterSkillButtonV2:OnUnInitialize()
end

function SM_Common_CharacterSkillButtonV2:NeedAutoTickSystem()
  return true
end

function SM_Common_CharacterSkillButtonV2:GetSubSystem()
  return self:GetSubModuleSystem("CharacterSkillButton")
end

function SM_Common_CharacterSkillButtonV2:OnSystemFunctionActive(Params, SystemFunctionType)
  local SkillButton = self:GetSubSystem()
  if not SkillButton then
    _SP.Logger.LogWarn("SM_Common_CharacterSkillButtonV2:OnSystemFunctionActive SkillButton is nil")
    return
  end
  SkillButton:ShowBySystemActive(true)
end

function SM_Common_CharacterSkillButtonV2:OnSystemFunctionDeActive(Params, SystemFunctionType)
  local SkillButton = self:GetSubSystem()
  if not SkillButton then
    _SP.Logger.LogWarn("SM_Common_CharacterSkillButtonV2:OnSystemFunctionDeActive SkillButton is nil")
    return
  end
  SkillButton:ShowBySystemActive(false)
end

function SM_Common_CharacterSkillButtonV2:SetUIOpen(IsOpen, UIName)
  if not UIName then
    _SP.Logger.LogWarn("SM_Common_CharacterSkillButtonV2:SetUIOpen UIName is nil, IsOpen : %s", tostring(IsOpen))
    return
  end
  if IsOpen then
    self:OpenWidget(UIName)
  else
    self:CloseWidget(UIName)
  end
end

function SM_Common_CharacterSkillButtonV2:SetShowVX_LeftKey(IsShow, IsPlayAnimEndTime)
end

function SM_Common_CharacterSkillButtonV2:SetShowVX_RightKey(IsShow)
end

local ForwardMethodNameList = {
  "OnShowFoolAnimation",
  "RefreshBindKeyState",
  "ShowSkillButtonByState",
  "UpdateSkillIcon",
  "SwitchToEasyMode"
}
for i = 1, #ForwardMethodNameList do
  local MethodName = ForwardMethodNameList[i]
  SM_Common_CharacterSkillButtonV2[MethodName] = function(self, ...)
    local SkillButton = self:GetSubSystem()
    if not SkillButton then
      _SP.Logger.LogWarn("SM_Common_CharacterSkillButtonV2:%s SkillButton is nil", MethodName)
      return
    end
    return SkillButton[MethodName](SkillButton, ...)
  end
end
return SM_Common_CharacterSkillButtonV2
