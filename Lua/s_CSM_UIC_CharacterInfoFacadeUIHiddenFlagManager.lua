local s_CSM_UIC_CharacterInfoFacadeUIHiddenFlagManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_UIC_CharacterInfoFacadeUIHiddenFlagManager:OnConstruct(waitingList)
  self.VisibilityFlagToSystemFunctionTypeMap = {
    [UE.ESPUIVisibilityFlag.StatusBar] = {
      _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BuffIcon,
      _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CharacterStatusBar,
      _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BattleHealthUI,
      _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SFT_CharacterSkillsUI_SkillNoticeIcon
    },
    [UE.ESPUIVisibilityFlag.Indicator] = {
      _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.NavigationTrack
    },
    [UE.ESPUIVisibilityFlag.MiniMap] = {
      _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BattleRadarUI
    }
  }
  self.VisibilityFlagEnumList = {
    UE.ESPUIVisibilityFlag.SoftLock,
    UE.ESPUIVisibilityFlag.HardLock,
    UE.ESPUIVisibilityFlag.StatusBar,
    UE.ESPUIVisibilityFlag.Indicator,
    UE.ESPUIVisibilityFlag.MiniMap
  }
  self.VisibilityFlagVisibleState = {}
  self.SystemFunctionDisableReason = "CharacterInfoFacadeUIHiddenFlagManager"
end

function s_CSM_UIC_CharacterInfoFacadeUIHiddenFlagManager:OnInitialize(waitingList)
  self.CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  local BattleDynamicUISubModule = self:GetOtherSubModule("BattleDynamicUI")
  if BattleDynamicUISubModule then
    self.LockWidgetSystem = BattleDynamicUISubModule:GetSubModuleSystem("LockWidgetSystem")
  end
  self.OnUIVisibilityFlagChangedHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSPUIVisibilityFlagChanged, self, self.OnCPPEventSPUIVisibilityFlagChanged)
end

function s_CSM_UIC_CharacterInfoFacadeUIHiddenFlagManager:OnInitializeNetworkData(waitingList)
end

function s_CSM_UIC_CharacterInfoFacadeUIHiddenFlagManager:OnActive()
end

function s_CSM_UIC_CharacterInfoFacadeUIHiddenFlagManager:OnClear(waitingList)
end

function s_CSM_UIC_CharacterInfoFacadeUIHiddenFlagManager:OnUnInitialize()
  if self.OnUIVisibilityFlagChangedHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnUIVisibilityFlagChangedHandle)
    self.OnUIVisibilityFlagChangedHandle = nil
  end
end

function s_CSM_UIC_CharacterInfoFacadeUIHiddenFlagManager:SetVisibleByEnumUIHiddenFlag(UIVisibilityFlag, bVisible)
  if UIVisibilityFlag == UE.ESPUIVisibilityFlag.All or UIVisibilityFlag == UE.ESPUIVisibilityFlag.None then
    return
  end
  if self.VisibilityFlagVisibleState[UIVisibilityFlag] ~= nil and self.VisibilityFlagVisibleState[UIVisibilityFlag] == bVisible then
    return
  end
  self.VisibilityFlagVisibleState[UIVisibilityFlag] = bVisible
  self:DispatchUIVisibilityFlag(UIVisibilityFlag, bVisible)
end

function s_CSM_UIC_CharacterInfoFacadeUIHiddenFlagManager:DispatchUIVisibilityFlag(UIVisibilityFlag, bVisible)
  if UIVisibilityFlag == UE.ESPUIVisibilityFlag.SoftLock then
    if self.LockWidgetSystem then
      if bVisible then
        self.LockWidgetSystem:EnableLockWidgetByLockType(false)
      else
        self.LockWidgetSystem:DisableLockWidgetByLockType(false)
      end
    end
  elseif UIVisibilityFlag == UE.ESPUIVisibilityFlag.HardLock then
    if self.LockWidgetSystem then
      if bVisible then
        self.LockWidgetSystem:EnableLockWidgetByLockType(true)
      else
        self.LockWidgetSystem:DisableLockWidgetByLockType(true)
      end
    end
  elseif self.VisibilityFlagToSystemFunctionTypeMap[UIVisibilityFlag] then
    for _, SystemFunctionType in pairs(self.VisibilityFlagToSystemFunctionTypeMap[UIVisibilityFlag]) do
      if bVisible then
        _SP.SystemFunctionController:StopSystemFunctionDisable(SystemFunctionType, self.SystemFunctionDisableReason)
      else
        _SP.SystemFunctionController:SetSystemFunctionDisable(SystemFunctionType, self.SystemFunctionDisableReason)
      end
    end
  end
end

function s_CSM_UIC_CharacterInfoFacadeUIHiddenFlagManager:RestoreAllHiddenUIVisibilityFlag()
  for UIVisibilityFlag, bVisible in pairs(self.VisibilityFlagVisibleState) do
    if not bVisible then
      self:DispatchUIVisibilityFlag(UIVisibilityFlag, true)
    end
  end
  self.VisibilityFlagVisibleState = {}
end

function s_CSM_UIC_CharacterInfoFacadeUIHiddenFlagManager:OnCPPEventSPUIVisibilityFlagChanged()
  if self.CharacterInfo == nil then
    return
  end
  local HiddenUIFlags = self.CharacterInfo:GetHiddenUIFlagEnumValues_CPP()
  local HiddenUIMap = {}
  for _, EnumValue in pairs(HiddenUIFlags) do
    HiddenUIMap[EnumValue] = true
  end
  for _, UIVisibilityFlagEnum in pairs(self.VisibilityFlagEnumList) do
    if HiddenUIMap[UE.ESPUIVisibilityFlag.All] then
      self:SetVisibleByEnumUIHiddenFlag(UIVisibilityFlagEnum, false)
    else
      self:SetVisibleByEnumUIHiddenFlag(UIVisibilityFlagEnum, not HiddenUIMap[UIVisibilityFlagEnum])
    end
  end
end

return s_CSM_UIC_CharacterInfoFacadeUIHiddenFlagManager
