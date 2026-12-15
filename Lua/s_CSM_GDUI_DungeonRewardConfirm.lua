local s_CSM_GDUI_DungeonRewardConfirm = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GDUI_DungeonRewardConfirm:OnConstruct(waitingList)
end

function s_CSM_GDUI_DungeonRewardConfirm:OnInitialize(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.DungeonsRewardConfirmUI,
    AudioID = 0,
    WidgetName = "UMG_Dungeon_Popup_New"
  })
end

function s_CSM_GDUI_DungeonRewardConfirm:OnUnInitialize()
  self.HandleProxy = nil
end

function s_CSM_GDUI_DungeonRewardConfirm:OnSystemFunctionActive(Params, WaitingList)
  if Params.ActiveParams and Params.ActiveParams.OpenDungeonsConfirmUI then
    self.DungeonID = Params.ActiveParams.OpenDungeonsConfirmUI.DungeonID
  else
    _SP.Logger.LogWarn("s_CSM_GDUI_DungeonRewardConfirm: OnSystemFunctionActive DungeonID is nil")
  end
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if not GlobalEventModule then
    _SP.Logger.LogWarn("s_CSM_GDUI_DungeonRewardConfirm:OnSystemFunctionActive GlobalEventModule not found")
  end
  self.RepeatableDungeonSystem = self:GetOtherSubModule("RepeatableDungeonSystem")
  if not self.RepeatableDungeonSystem then
    _SP.Logger.LogWarn("s_CSM_GDUI_DungeonRewardConfirm: OnInitialize RepeatableDungeonSystem is nil")
  end
  self.CommonSystem = self.RepeatableDungeonSystem:GetSubModuleSystem("Common")
  local DungeonTypeID = -1
  local P_RepeatableDungeonsConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, self.DungeonID)
  if P_RepeatableDungeonsConfig then
    DungeonTypeID = P_RepeatableDungeonsConfig.DungeonTypeID
  else
    _SP.Logger.LogCfgError("P_RepeatableDungeonsTable", self.DungeonID, nil, "s_CSM_GDUI_DungeonRewardConfirm: OnInitialize P_RepeatableDungeonsConfig is nil")
    return
  end
  local ContinuousTimes
  local DungeonData = self.CommonSystem:GetDungeonData(self.DungeonID)
  if not DungeonData then
    _SP.Logger.LogWarn("s_CSM_GDUI_DungeonRewardConfirm: OnInitialize DungeonData is nil")
    return
  end
  local WorldDungeonData = self.RepeatableDungeonSystem:GetWorldDungeonInfo(DungeonData.DungeonGroup)
  if WorldDungeonData then
    ContinuousTimes = WorldDungeonData.ContinuousTimes
  end
  ContinuousTimes = ContinuousTimes or DungeonData.ContinuousTimes or 1
  local P_DungeonsTypeConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_DungeonsTypeTable, DungeonTypeID)
  if P_DungeonsTypeConfig then
    local IsUnlockMultiReward = true
    local MultiRewardConditionId = P_DungeonsTypeConfig.MultiRewardCondition
    if 0 ~= (MultiRewardConditionId or 0) and GlobalEventModule and GlobalEventModule.IsUnlockConditionReached then
      IsUnlockMultiReward = GlobalEventModule:IsUnlockConditionReached(MultiRewardConditionId)
    end
    if IsUnlockMultiReward then
      self.MultiRewardRate = P_DungeonsTypeConfig.MultiReward
      if self.MultiRewardRate < 1 then
        _SP.Logger.LogWarn("s_CSM_GDUI_DungeonRewardConfirm: OnInitialize MultiRewardRate is less than 1")
        self.MultiRewardRate = 1
      end
    else
      self.MultiRewardRate = 1
    end
    self.SingleCost = (P_DungeonsTypeConfig.VitalityCost or 30) * ContinuousTimes
    self.MultiCost = self.SingleCost * self.MultiRewardRate
  else
    _SP.Logger.LogWarn("s_CSM_GDUI_DungeonRewardConfirm: OnInitialize P_DungeonsTypeConfig is nil")
    return
  end
  self.ParentSubModule:OpenWidget("UMG_Dungeon_Popup_New")
  self:_RequestMultiRewardActivityData(DungeonData.DungeonTypeInstID)
end

function s_CSM_GDUI_DungeonRewardConfirm:TryExitSystem()
  self.CommonSystem.Util:OnClickClose()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
  end
end

function s_CSM_GDUI_DungeonRewardConfirm:TryAbandon()
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("s_CSM_GDUI_DungeonRewardConfirm:TryAbandon PopupModule is nil")
    return
  end
  local Args = {}
  Args.title = ""
  Args.content = _SP.MultiLanguageManager:GetLanguageTransData(1010600089)
  Args.luaObject = self
  
  function Args.cancelCallBack()
  end
  
  Args.confirmCallBack = self.AbandonSettlement
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  PopupSystem:OnOpenDialog(Args)
end

function s_CSM_GDUI_DungeonRewardConfirm:AbandonSettlement()
  self.CommonSystem.Util:OnClickAbandon()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
  end
end

function s_CSM_GDUI_DungeonRewardConfirm:GetCanbMulti()
  return self.MultiRewardRate > 1
end

function s_CSM_GDUI_DungeonRewardConfirm:GetbIsEnough(bIsMulti)
  if bIsMulti then
    return _SP.NetWork:GetStaminaCur() >= self.MultiCost
  else
    return _SP.NetWork:GetStaminaCur() >= self.SingleCost
  end
end

function s_CSM_GDUI_DungeonRewardConfirm:TrySettlement(bIsMulti)
  if bIsMulti and not self:GetCanbMulti() then
    _SP.Logger.LogWarn("s_CSM_GDUI_DungeonRewardConfirm:TrySettlement() can not Settlement Double")
    return
  end
  local bIsEnough = self:GetbIsEnough(bIsMulti)
  if bIsEnough then
    if bIsMulti then
      local DungeonData = self.CommonSystem:GetDungeonData(self.DungeonID)
      if not DungeonData then
        _SP.Logger.LogWarn("RepeatableDungeonUtil:OnClickDouble DungeonData is nil")
        return
      end
      if not self.CommonSystem.Util:CheckChallengeCount(DungeonData.DungeonTypeInstID, self.MultiRewardRate) then
        _SP.Logger.Log("RepeatableDungeonUtil:OnClickDouble ChallengeCount is max")
        local Popup = self:GetOtherSubModule("Popup")
        if Popup then
          Popup:ShowToastWidgetByID(1010600052)
        end
        return
      end
      self.CommonSystem.Util:OnClickDouble({
        MultiRate = self.MultiRewardRate
      })
    else
      self.CommonSystem.Util:OnClickSingle()
    end
    if self.HandleProxy then
      self.HandleProxy:TryExitSystem()
    end
  elseif self:GetOtherSubModule("Popup") then
    self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1010600088)
    _SP.SystemFunctionController:SwitchGroupByUserOperation("CommonStamina", {
      StaminaType = _SP.DataManager.DataEnumTypeConfig.StaminaType.Common
    }, "StaminaExchangeUI")
  end
end

function s_CSM_GDUI_DungeonRewardConfirm:GetMultiRate()
  return self.MultiRewardRate
end

function s_CSM_GDUI_DungeonRewardConfirm:GetCost(bIsDouble)
  if bIsDouble then
    return self.MultiCost
  else
    return self.SingleCost
  end
end

function s_CSM_GDUI_DungeonRewardConfirm:GetDungeonTypeInstID()
  if self.CommonSystem and self.CommonSystem.GetDungeonData and self.DungeonID then
    local DungeonData = self.CommonSystem:GetDungeonData(self.DungeonID)
    if DungeonData then
      return DungeonData.DungeonTypeInstID
    else
      _SP.Logger.Log("RepeatableDungeonUtil:OnClickDouble DungeonData is nil  DungeonID:", tostring(self.DungeonID))
    end
  else
    _SP.Logger.Log("s_CSM_GDUI_DungeonRewardConfirm:GetDungeonTypeInstID GetDungeonTypeInstID Data Incomplete")
  end
end

function s_CSM_GDUI_DungeonRewardConfirm:OnInitializeNetworkData(waitingList)
end

function s_CSM_GDUI_DungeonRewardConfirm:OnActive()
end

function s_CSM_GDUI_DungeonRewardConfirm:OnClear(waitingList)
end

function s_CSM_GDUI_DungeonRewardConfirm:_RequestMultiRewardActivityData(DungeonTypeInstID)
  _SP.Logger.Log("s_CSM_GDUI_DungeonRewardConfirm:_RequestMultiRewardActivityData: MultiRewardActivityModule :  ", tostring(DungeonTypeInstID))
  local MultiRewardActivityModule = self:GetOtherSubModule("MultiRewardActivity")
  if MultiRewardActivityModule and DungeonTypeInstID then
    local PlayType = _SP.DataManager.DataEnumTypeConfig.MultiRewardActivityPlayType.Dungeon
    MultiRewardActivityModule:RequestMultiRewardActivityData(PlayType, DungeonTypeInstID)
  else
    _SP.Logger.Log("s_CSM_GDUI_DungeonRewardConfirm:_RequestMultiRewardActivityData: MultiRewardActivityModule is nil!!!   DungeonTypeInstID: ", tostring(DungeonTypeInstID))
  end
end

return s_CSM_GDUI_DungeonRewardConfirm
