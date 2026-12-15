local SM_Common_CharacterSkillButton = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_CharacterSkillButton.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SubModule_SkillsButton/SMC_Common_CharacterSkillButton"):New()
local UMG_NameType = {
  SkillBtnUI = "UMG_SkillCharacter"
}

function SM_Common_CharacterSkillButton:OnInitialize(MainModuleConfig)
  self.VMValueTab = {}
  self.ProxyHandle = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.CharacterSkillButton,
    WidgetName = "UMG_SkillCharacter"
  })
end

function SM_Common_CharacterSkillButton:OnUnInitialize()
  self.VMValueTab = {}
end

function SM_Common_CharacterSkillButton:CollectSubSystem(SubSystems)
end

function SM_Common_CharacterSkillButton:SetUIOpen(IsOpen)
  if not IsOpen then
    self:CloseWidget(UMG_NameType.SkillBtnUI)
  else
    self:OpenWidget(UMG_NameType.SkillBtnUI)
  end
end

function SM_Common_CharacterSkillButton:OnShowFoolAnimation(InType)
  local UMG_SkillCharacter = self:GetViewModel():GetWidgetLuaObject("UMG_SkillCharacter")
  if not UMG_SkillCharacter then
    return
  end
  UMG_SkillCharacter:OnShowFoolAnimation(InType)
end

function SM_Common_CharacterSkillButton:OnRoleChange()
  if _SP.WorldStateSystem:GetCurrentWorldState() ~= UE.EWorldState.EWS_Fight then
    return
  end
  local c_UMG_Ultimate = self:GetViewModel():GetWidgetLuaObject(UMG_NameType.SkillBtnUI)
  if not c_UMG_Ultimate then
    return
  end
  c_UMG_Ultimate:OnRoleChange()
end

function SM_Common_CharacterSkillButton:UpdateUltimateBarPercent(UltimateValueCur, UltimateValueMax)
  local c_UMG_Ultimate = self:GetViewModel():GetWidgetLuaObject(UMG_NameType.SkillBtnUI)
  if not c_UMG_Ultimate then
    return
  end
  c_UMG_Ultimate:UpdateUltimateBarPercent(UltimateValueCur, UltimateValueMax)
end

function SM_Common_CharacterSkillButton:UpdateUltimateCD(UltimateCDMax, UltimateCDCur, UltimateCDTime)
  local c_UMG_Ultimate = self:GetViewModel():GetWidgetLuaObject(UMG_NameType.SkillBtnUI)
  if not c_UMG_Ultimate then
    return
  end
  c_UMG_Ultimate:UpdateUltimateCD(UltimateCDMax, UltimateCDCur, UltimateCDTime)
end

function SM_Common_CharacterSkillButton:UpdateExecutionPercent(ExecutionCD)
end

function SM_Common_CharacterSkillButton:SetShowExecutionBtn(IsShow)
  local c_UMG_Ultimate = self:GetViewModel():GetWidgetLuaObject(UMG_NameType.SkillBtnUI)
  if not c_UMG_Ultimate then
    return
  end
  c_UMG_Ultimate:SetShowExecutionBtn(IsShow)
end

function SM_Common_CharacterSkillButton:SetShowVX_LeftKey(IsShow, IsPlayAnimEndTime)
end

function SM_Common_CharacterSkillButton:SetShowVX_RightKey(IsShow)
end

function SM_Common_CharacterSkillButton:RefreshBindKeyState()
  local c_UMG_Ultimate = self:GetViewModel():GetWidgetLuaObject(UMG_NameType.SkillBtnUI)
  if not c_UMG_Ultimate then
    return
  end
  c_UMG_Ultimate:RefreshBindKeyState()
end

function SM_Common_CharacterSkillButton:ShowSkillButtonByState(SkillButtonStateInfo)
  local c_UMG_Ultimate = self:GetViewModel():GetWidgetLuaObject(UMG_NameType.SkillBtnUI)
  if not c_UMG_Ultimate then
    return
  end
  c_UMG_Ultimate:ShowSkillButtonByState(SkillButtonStateInfo)
end

function SM_Common_CharacterSkillButton:UpdateSkillIcon()
  local c_UMG_Ultimate = self:GetViewModel():GetWidgetLuaObject(UMG_NameType.SkillBtnUI)
  if not c_UMG_Ultimate then
    return
  end
  c_UMG_Ultimate:UpdateSkillIcon()
end

function SM_Common_CharacterSkillButton:UpdateCastSkillState(SkillGroupID)
  local c_UMG_Ultimate = self:GetViewModel():GetWidgetLuaObject(UMG_NameType.SkillBtnUI)
  if not c_UMG_Ultimate then
    return
  end
  c_UMG_Ultimate:UpdateCastSkillState(SkillGroupID)
end

return SM_Common_CharacterSkillButton
