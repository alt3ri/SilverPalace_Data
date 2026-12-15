local c_UMG_Common_Operation = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_Operation:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Operation5 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Operation4 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Operation3 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Operation2 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Operation1 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Vis_Operation5 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Operation4 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Operation3 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Operation2 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Operation1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Operation6 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Vis_Operation6 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Operation7 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Vis_Operation7 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_OperationButton7 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_OperationButton6 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_OperationButton5 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_OperationButton4 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_OperationButton3 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_OperationButton2 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_OperationButton1 = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WidgetBinding.Vis_Operation1 = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Vis_Operation2 = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Vis_Operation3 = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Vis_Operation4 = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Vis_Operation5 = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Vis_Operation6 = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Vis_Operation7 = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Text_Operation1 = ""
  self.WidgetBinding.Text_Operation2 = ""
  self.WidgetBinding.Text_Operation3 = ""
  self.WidgetBinding.Text_Operation4 = ""
  self.WidgetBinding.Text_Operation5 = ""
  self.WidgetBinding.Text_Operation6 = ""
  self.WidgetBinding.Text_Operation7 = ""
  self.WidgetBinding.Text_OperationButton1 = ""
  self.WidgetBinding.Text_OperationButton2 = ""
  self.WidgetBinding.Text_OperationButton3 = ""
  self.WidgetBinding.Text_OperationButton4 = ""
  self.WidgetBinding.Text_OperationButton5 = ""
  self.WidgetBinding.Text_OperationButton6 = ""
  self.WidgetBinding.Text_OperationButton7 = ""
  self.bInRide = false
  self.bInDeclareWar = false
  self.bInFlyingHorse = false
  self.bInFalling = false
  self.bInFollow = false
  self.bInHoldHand = false
  self.OperationTypeMap = {}
  self.OperationEntryMap = {}
  self.CurOperationList = {}
  self.SpecialMoveSystem_CPP = UE.USPSpecialMoveManager.Get(_SP.GetWorld())
  self.MaxOperationCount = self.WidgetBP.MaxOperationCount or 7
  self.CurOperationType = _SP.DataManager.DataEnumTypeConfig.OperationType.Normal
  self.CurListenSystemFunctionTypeMap = {}
  self.WorldEnemyEncounterModule = self:GetOtherSubModule("WorldEnemyEncounter")
  if self.WorldEnemyEncounterModule then
    self.OnDeclareWarStateChangedHandle = self.WorldEnemyEncounterModule:RegisterOnSelectableTargetStateChange(self, self.OnDeclareWarStateChanged)
  end
  self.RomanticDateModule = self:GetOtherSubModule("RomanticDate")
  if self.RomanticDateModule then
    self.RomanticDateInteractionChangedHandle = self.RomanticDateModule:RegisterRomanticDateInteractionChanged(self, self.OnRomanticDateInteractionChanged)
  end
  self.RoleManagerModule = self:GetOtherSubModule("RoleManager")
  self.RoleManagerSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  self:InitConfig()
  self.OnSystemFunctionEnableChangedHandle = _SP.SystemFunctionController:RegisterOnSystemFunctionEnable(self, self.OnSystemFunctionEnableChanged)
  self.OnSystemFunctionUnlockStateChangedHandle = _SP.SystemFunctionController:RegisterOnSystemFunctionUnlock(self, self.OnSystemFunctionUnlockStateChanged)
  self.bInCustomOperationState = false
  self.DynamicalOperationMap = {}
  self.CharacterInfoFacade = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  self.InputSystem = self:GetOtherSubModule("InputSystem")
  if self.InputSystem then
    self.InputStateChangedHandle = self.InputSystem:RegisterOnInputStateChanged(self, self.OnInputStateChanged)
  end
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnDeviceTypeChanged)
  self.OperationTextCacheMap = {}
end

function c_UMG_Common_Operation:OnUnInitialize()
  if self.WorldEnemyEncounterModule then
    self.WorldEnemyEncounterModule:UnRegisterOnSelectableTargetStateChange(self.OnDeclareWarStateChangedHandle)
  end
  if self.RomanticDateModule and self.RomanticDateInteractionChangedHandle then
    self.RomanticDateModule:UnRegisterRomanticDateInteractionChanged(self.RomanticDateInteractionChangedHandle)
    self.RomanticDateInteractionChangedHandle = nil
  end
  if self.OnSystemFunctionEnableChangedHandle then
    _SP.SystemFunctionController:UnRegisterOnSystemFunctionEnable(self.OnSystemFunctionEnableChangedHandle)
    self.OnSystemFunctionEnableChangedHandle = nil
  end
  if self.OnSystemFunctionUnlockStateChangedHandle then
    _SP.SystemFunctionController:UnRegisterOnSystemFunctionUnlock(self.OnSystemFunctionUnlockStateChangedHandle)
    self.OnSystemFunctionUnlockStateChangedHandle = nil
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  if self.InputSystem and self.InputStateChangedHandle then
    self.InputSystem:UnRegisterOnInputStateChanged(self.InputStateChangedHandle)
    self.InputStateChangedHandle = nil
  end
end

function c_UMG_Common_Operation:OnShow()
  self:UpdateOperation()
end

function c_UMG_Common_Operation:OnHidden()
end

function c_UMG_Common_Operation:OnCoreTick(DeltaTime)
  self:DynamicalCheckFunction()
  if self.bInCustomOperationState then
    return
  end
  self.bInFalling = self.RoleManagerSystem and self.RoleManagerSystem:Vr_IsFalling() or false
  if self.RoleManagerModule then
    local bIsRiding, bWithWigs, bGrounded = self.RoleManagerModule:GetRidingStateDetail()
    self.bInRide = bIsRiding
    if bWithWigs and not bGrounded then
      self.bInFlyingHorse = true
    else
      self.bInFlyingHorse = false
    end
  end
  self:CheckOperationType()
end

function c_UMG_Common_Operation:InitConfig()
  local OperationTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_OperationTable) or {}
  if not OperationTable then
    return
  end
  for _, Row in pairs(OperationTable) do
    local OperationType = Row.OperationType
    if OperationType then
      self.OperationTypeMap[OperationType] = Row.EntryList or {}
    end
  end
  self.OperationEntryMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_OperationEntryTable) or {}
end

function c_UMG_Common_Operation:CheckOperationType()
  local DesiredOperationType = self:GetDesiredOperationType()
  if self.CurOperationType ~= DesiredOperationType then
    self.CurOperationType = DesiredOperationType
    self:UpdateOperation()
  end
end

function c_UMG_Common_Operation:GetDesiredOperationType()
  if _SP.CommonDefine.ModuleType.HorseRace == _SP.ModuleManager.CurrentModuleType then
    return _SP.DataManager.DataEnumTypeConfig.OperationType.HorseRace
  end
  if self.bInRide then
    if self.bInFlyingHorse then
      return _SP.DataManager.DataEnumTypeConfig.OperationType.FlyingHorse
    end
    if self.bInFalling then
      return _SP.DataManager.DataEnumTypeConfig.OperationType.FallingHorse
    end
    return _SP.DataManager.DataEnumTypeConfig.OperationType.Ride
  else
    if self.bInFalling then
      return _SP.DataManager.DataEnumTypeConfig.OperationType.Falling
    end
    if self.bInDeclareWar then
      return _SP.DataManager.DataEnumTypeConfig.OperationType.DeclareWar
    end
    if self.bInFollow then
      return _SP.DataManager.DataEnumTypeConfig.OperationType.Follow
    end
    if self.bInHoldHand then
      return _SP.DataManager.DataEnumTypeConfig.OperationType.HoldHand
    end
  end
  return _SP.DataManager.DataEnumTypeConfig.OperationType.Normal
end

function c_UMG_Common_Operation:UpdateOperation()
  _SP.Logger.Log("c_UMG_Common_Operation:UpdateOperation() OperationType is", self.CurOperationType)
  local TempOperationList = self.OperationTypeMap[self.CurOperationType]
  if not TempOperationList then
    _SP.Logger.LogWarn("c_UMG_Common_Operation:UpdateOperation() OperationTypeMap is nil,OperationType", self.CurOperationType)
    return
  end
  self.CurListenSystemFunctionTypeMap = {}
  self.DynamicalOperationMap = {}
  self.CurOperationList = {}
  local OperationList = {}
  for _, OperationEntryID in pairs(TempOperationList) do
    local Config = self.OperationEntryMap[OperationEntryID]
    if Config then
      if Config.SystemFunctionType then
        self.CurListenSystemFunctionTypeMap[Config.SystemFunctionType] = true
        if _SP.SystemFunctionController:IsSystemFunctionEnable(Config.SystemFunctionType) and _SP.SystemFunctionController:IsSystemFunctionUnlock(Config.SystemFunctionType) and _SP.SystemFunctionController:IsSystemFunctionValid(Config.SystemFunctionType) then
          OperationList[#OperationList + 1] = OperationEntryID
        end
      elseif Config.CheckFunctionName then
        if self[Config.CheckFunctionName] then
          local DesireOperationEntryIDs = self[Config.CheckFunctionName](self)
          if 1 == Config.bNeedTickCheckFunction then
            self.DynamicalOperationMap[OperationEntryID] = _SP.SPUtil.clone(DesireOperationEntryIDs) or nil
          end
          if DesireOperationEntryIDs and #DesireOperationEntryIDs > 0 then
            for i, DesireOperationEntryID in ipairs(DesireOperationEntryIDs) do
              OperationList[#OperationList + 1] = DesireOperationEntryID
            end
          end
        end
      else
        OperationList[#OperationList + 1] = OperationEntryID
      end
    end
  end
  local TextVMPrefix = "Text_Operation"
  local VisVMPrefix = "Vis_Operation"
  local TextButtonVMPrefix = "Text_OperationButton"
  self.CurOperationList = OperationList
  local DateIndex = 1
  for index = self.MaxOperationCount, 1, -1 do
    local TextVMName = TextVMPrefix .. index
    local VisVMName = VisVMPrefix .. index
    local TextButtonVMName = TextButtonVMPrefix .. index
    if index > #OperationList then
      self:SetWidgetLuaBindingValue(VisVMName, UE.ESlateVisibility.Collapsed)
    else
      local OperationEntryID = OperationList[DateIndex]
      if OperationEntryID and self.OperationEntryMap[OperationEntryID] then
        local Config = self.OperationEntryMap[OperationEntryID]
        self:SetWidgetLuaBindingLocalizedText(TextVMName, Config.DescID)
        self:SetWidgetLuaBindingValue(VisVMName, UE.ESlateVisibility.SelfHitTestInvisible)
        if Config.OperationText then
          local mappingText = _SP.RichTextUtil.TryRichTextConversation(Config.OperationText)
          if "" == mappingText then
            if self.OperationTextCacheMap[OperationEntryID] then
              self:SetWidgetLuaBindingValue(TextButtonVMName, self.OperationTextCacheMap[OperationEntryID].MappingKey)
            end
          else
            self:SetWidgetLuaBindingValue(TextButtonVMName, Config.OperationText)
            self.OperationTextCacheMap[OperationEntryID] = {
              InputAction = Config.OperationText,
              MappingKey = mappingText
            }
          end
        else
          self:SetWidgetLuaBindingValue(TextButtonVMName, "")
        end
      end
      DateIndex = DateIndex + 1
    end
  end
end

function c_UMG_Common_Operation:GetWidgetByOperationEntryID(OperationEntryID)
  local OperationList = self.CurOperationList
  local DateIndex = 1
  for index = self.MaxOperationCount, 1, -1 do
    local widget = self.WidgetBP["UMG_CommonActionEntry_Operation" .. tostring(index)]
    local OperationID = OperationList[DateIndex]
    if OperationID == OperationEntryID then
      return widget
    end
    DateIndex = DateIndex + 1
  end
  return nil
end

function c_UMG_Common_Operation:OnDeclareWarStateChanged(NPCInstanceID, bDeclareWar, TargetLocation)
  if bDeclareWar then
    self.bInDeclareWar = true
  else
    self.bInDeclareWar = false
  end
end

function c_UMG_Common_Operation:OnDeviceTypeChanged()
  for OperationEntryID, Info in pairs(self.OperationTextCacheMap) do
    local mappingText = _SP.RichTextUtil.TryRichTextConversation(Info.InputAction)
    Info.MappingKey = mappingText
  end
end

function c_UMG_Common_Operation:OnInputStateChanged(oldInputState, newInputState)
  self:UpdateOperation()
end

function c_UMG_Common_Operation:OnRomanticDateInteractionChanged(InteractionType)
  if InteractionType == _SP.DataManager.DataEnumTypeConfig.RomanticDateInteractionType.HoldHand then
    self.bInFollow = false
    self.bInHoldHand = true
  elseif InteractionType == _SP.DataManager.DataEnumTypeConfig.RomanticDateInteractionType.Follow then
    self.bInHoldHand = false
    self.bInFollow = true
  else
    self.bInHoldHand = false
    self.bInFollow = false
  end
end

function c_UMG_Common_Operation:OnSystemFunctionEnableChanged(SystemFunctionType, IsEnable, Params)
  if self.CurListenSystemFunctionTypeMap[SystemFunctionType] then
    self:UpdateOperation()
  end
  if SystemFunctionType == _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BanSprint then
    self:UpdateOperationEntryList({30})
  end
end

function c_UMG_Common_Operation:OnSystemFunctionUnlockStateChanged(SystemFunctionType, IsUnlock, Params)
  if self.CurListenSystemFunctionTypeMap[SystemFunctionType] then
    self:UpdateOperation()
  end
end

function c_UMG_Common_Operation:SetCurOperationType(InOperationType)
  if not InOperationType then
    self.bInCustomOperationState = false
    return
  end
  self.bInCustomOperationState = true
  if self.CurOperationType ~= InOperationType then
    self.CurOperationType = InOperationType
    self:UpdateOperation()
  end
end

function c_UMG_Common_Operation:DynamicalCheckFunction()
  local bUpdateOperation = false
  for OperationEntryID, PrevDesireOperationEntryIDs in pairs(self.DynamicalOperationMap) do
    local Config = self.OperationEntryMap[OperationEntryID]
    if Config and Config.CheckFunctionName and self[Config.CheckFunctionName] then
      local DesireOperationEntryIDs = self[Config.CheckFunctionName](self)
      local bSame = _SP.SPUtil.TableIsSame(PrevDesireOperationEntryIDs, DesireOperationEntryIDs)
      if not bSame then
        bUpdateOperation = true
        break
      end
    end
  end
  if bUpdateOperation then
    self:UpdateOperation()
  end
end

function c_UMG_Common_Operation:UpdateOperationEntryList(InOperationTypeEntryIDList)
  if not InOperationTypeEntryIDList or not self.CurOperationType then
    return
  end
  local TempMap = {}
  local TempOperationList = self.OperationTypeMap[self.CurOperationType]
  for _, OperationID in pairs(TempOperationList or {}) do
    TempMap[OperationID] = true
  end
  for _, OperationID in pairs(InOperationTypeEntryIDList) do
    if TempMap[OperationID] then
      self:UpdateOperation()
      break
    end
  end
end

function c_UMG_Common_Operation:CheckWalkOrRun()
  if not self.CharacterInfoFacade or 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    return {}
  end
  if _SP.SystemFunctionController:IsSystemFunctionEnable(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.JustWalk) or _SP.SystemFunctionController:IsSystemFunctionEnable(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.JustRun) then
    return {}
  end
  local bInWalk = self.CharacterInfoFacade:GetCharacterWalkMode()
  if bInWalk then
    return {9}
  else
    return {8}
  end
end

function c_UMG_Common_Operation:CheckEnterFlyHorse()
  if not self.RoleManagerModule then
    return {}
  end
  local bCanEnterFlyHorse = self.RoleManagerModule:CanVehicleEnterFlyingMode()
  if bCanEnterFlyHorse then
    return {11}
  else
    return {}
  end
end

function c_UMG_Common_Operation:CheckCanHorseDrift()
  if not self.CharacterInfoFacade then
    return {}
  end
  local Ret, bCanEnterDrift = self.CharacterInfoFacade:GetRidingCanEnterDrift()
  if bCanEnterDrift then
    return {3}
  else
    return {}
  end
end

function c_UMG_Common_Operation:CheckCanSprint()
  if not _SP.SystemFunctionController:IsSystemFunctionEnable(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BanSprint) and not _SP.SystemFunctionController:IsSystemFunctionEnable(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.JustWalk) and _SP.SystemFunctionController:IsSystemFunctionEnable(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Sprint) and _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Sprint) then
    return {7}
  else
    return {}
  end
end

function c_UMG_Common_Operation:CheckJumpType()
  if self.SpecialMoveSystem_CPP then
    local bIsVaultOrMantleManualValid = self.SpecialMoveSystem_CPP:IsVaultOrMantleManualValid()
    if bIsVaultOrMantleManualValid then
      return {31}
    end
  end
  if _SP.SystemFunctionController:IsSystemFunctionEnable(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Jump) and _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Jump) then
    return {19}
  end
  return {}
end

return c_UMG_Common_Operation
