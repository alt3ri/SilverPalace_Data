local SM_Common_GameDungeonUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_GameDungeonUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_GameDungeonUI/SMC_Common_GameDungeonUI"):New()
SM_Common_GameDungeonUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_GameDungeonUI/SL_Common_GameDungeonUI"):New()

function SM_Common_GameDungeonUI:OnInitialize(MainModuleConfig)
  self:_registerDungeonUIDispatcher()
  self.RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(self.SubModuleConfig.AudioIDs, "DungeonUIModule")
end

function SM_Common_GameDungeonUI:OnUnInitialize()
  self:_unregisterDungeonUIDispatcher()
  _SP.AudioUtil.ReleaseAudioEventAssetByTab(self.SubModuleConfig.AudioIDs)
end

function SM_Common_GameDungeonUI:ReqOpenRepeatableDungeons(DungeonID)
  local CurDungeonID = DungeonID
  if not DungeonID then
    CurDungeonID = self:GetSubModuleSystem("DungeonInfo"):GetCurDungeonID()
  end
  if self.RepeatableDungeonSystemModule then
    self.RepeatableDungeonSystemModule:ReqEnterDungeon(CurDungeonID)
  end
end

function SM_Common_GameDungeonUI:GetCurDungeonTaskUI_IconActiveWidgetIndex()
  local DungeonTask_Lua = self:GetViewModel():GetWidgetLuaObject("UMG_Dungeon_Task")
  if DungeonTask_Lua then
    return DungeonTask_Lua:GetCurDungeonTaskUI_IconActiveWidgetIndex()
  end
  return 0
end

function SM_Common_GameDungeonUI:ShowDungeonSettlementUI(ParamTable)
  _SP.Logger.Log("SM_Common_GameDungeonUI:ShowDungeonSettlementUI")
  if self.DungeonsSettlementUIHandle then
    self:CloseDungeonSettlementUI()
  end
  self.SettlementParam = ParamTable
  if self.SettlementParam.Victory == true then
    self.DungeonsSettlementUIHandle = _SP.SystemFunctionController:SwitchMutexGroup("GameDungeonSettlementUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "active_reason", self.SettlementParam, false)
  elseif self.SettlementParam.Luaobject and self.SettlementParam.Callback then
    local StaminaCost
    local DungeonData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, self.SettlementParam.DungeonID)
    if DungeonData then
      local TypeInstData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_DungeonsTypeTable, DungeonData.DungeonTypeID)
      if TypeInstData then
        StaminaCost = TypeInstData.VitalityCost
      end
    end
    local bNeedStaminaCost = StaminaCost and StaminaCost > 0
    local Param = {
      ID = _SP.DataManager.DataEnumTypeConfig.CommonFailType.RepeatableDungeon,
      DungeonID = self.SettlementParam.DungeonID,
      CurrencyList = bNeedStaminaCost and {
        [1] = _SP.DataManager.DataEnumTypeConfig.PlayerDataType.Stamina
      } or nil,
      BtnParams = {
        {
          Enm = _SP.DataManager.DataEnumTypeConfig.FailButton.Exit,
          Luaobject = self.SettlementParam.Luaobject,
          Callback = self.SettlementParam.Callback
        },
        {
          Enm = _SP.DataManager.DataEnumTypeConfig.FailButton.Retry,
          Luaobject = self,
          Callback = self.ClickRetryCallback,
          CurrencyID = bNeedStaminaCost and _SP.DataManager.DataEnumTypeConfig.PlayerDataType.Stamina or nil,
          CurrencyCost = bNeedStaminaCost and StaminaCost or nil,
          CurrencyRichText = bNeedStaminaCost and "<img id=\"icon_item_770003\"/>" or nil,
          RemainCount = self.SettlementParam.RemainCount
        }
      }
    }
    self.DeathUIHandle = _SP.SystemFunctionController:SwitchMutexGroup("DeathUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "DeathUI", Param)
    if not self.DeathUIHandle then
      _SP.Logger.LogWarn("SM_Common_GameDungeonUI:ShowDungeonSettlementUI DeathUI open failed")
    end
  else
    local Param = {
      ID = _SP.DataManager.DataEnumTypeConfig.CommonFailType.ConfirmOnly,
      CurrencyList = {
        [1] = _SP.DataManager.DataEnumTypeConfig.PlayerDataType.Stamina
      },
      BtnParams = {
        {
          Enm = _SP.DataManager.DataEnumTypeConfig.FailButton.Exit,
          Luaobject = self,
          Callback = self.CloseDeathUI
        }
      }
    }
    self.DeathUIHandle = _SP.SystemFunctionController:SwitchMutexGroup("DeathUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "DeathUI", Param)
    if not self.DeathUIHandle then
      _SP.Logger.LogWarn("SM_Common_GameDungeonUI:ShowDungeonSettlementUI DeathUI open failed")
    end
  end
end

function SM_Common_GameDungeonUI:CloseDeathUI()
  if self.DeathUIHandle then
    self.DeathUIHandle:OnSystemExit()
    self.DeathUIHandle = nil
  end
end

function SM_Common_GameDungeonUI:ClickRetryCallback()
  if self.DeathUIHandle then
    self.DeathUIHandle:OnSystemExit()
    self.DeathUIHandle = nil
  end
  self:RetryDungeon()
end

function SM_Common_GameDungeonUI:CloseDungeonSettlementUI()
  _SP.Logger.Log("SM_Common_GameDungeonUI:CloseDungeonSettlementUI")
  if self.DungeonsSettlementUIHandle then
    self.DungeonsSettlementUIHandle:OnSystemExit()
    self.DungeonsSettlementUIHandle = nil
    local SM_GameDungeonSettlementUI = self:GetOtherSubModule("GameDungeonSettlementUI")
    if not SM_GameDungeonSettlementUI then
      _SP.Logger.LogError("SM_Common_GameDungeonUI:CloseDungeonSettlementUI GameDungeonSettlementUI is nil pls check")
      return
    end
    local DungeonSettlementSystem = SM_GameDungeonSettlementUI:GetSubModuleSystem("GameDungeonSettlementUI")
    if DungeonSettlementSystem.CurrWidgetName then
      self:CloseWidget(DungeonSettlementSystem.CurrWidgetName)
      DungeonSettlementSystem.CurrWidgetName = nil
    end
  end
  if self.DeathUIHandle then
    self.DeathUIHandle:OnSystemExit()
    self.DeathUIHandle = nil
  end
end

function SM_Common_GameDungeonUI:ShowDialog(ContentId)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("SM_Common_GameDungeonUI:ShowDialog Popup is nil")
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1010600008)
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(ContentId)
  
  function args.cancelCallBack()
  end
  
  args.confirmCallBack = self.RetryDungeon
  args.luaObject = self
  if not PopupSystem then
    _SP.Logger.LogWarn("SM_Common_GameDungeonUI:ShowDialog PopupSystem is nil")
    return
  end
  PopupSystem:OnOpenDialog(args)
end

function SM_Common_GameDungeonUI:RetryDungeon()
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.Dungeon then
    local DungeonModule = _SP.ModuleManager:GetSubModule("DungeonModule")
    if nil ~= DungeonModule then
      DungeonModule:ReChallenge()
    end
  else
    self:ReqOpenRepeatableDungeons(self.SettlementParam.DungeonID)
  end
end

function SM_Common_GameDungeonUI:_registerDungeonUIDispatcher()
  local DungeonUIDispatcher = self:GetOtherSubModule("DungeonUIDispatcher")
  if DungeonUIDispatcher then
    DungeonUIDispatcher:RegisterEvent(DungeonUIDispatcher.EventEnum.ShowDungeonSettlementUI, self, self.ShowDungeonSettlementUI)
    DungeonUIDispatcher:RegisterEvent(DungeonUIDispatcher.EventEnum.CloseDungeonSettlementUI, self, self.CloseDungeonSettlementUI)
    _SP.Logger.Log("SM_Common_GameDungeonUI: _registerDungeonUIDispatcher Success")
  end
end

function SM_Common_GameDungeonUI:_unregisterDungeonUIDispatcher()
  local DungeonUIDispatcher = self:GetOtherSubModule("DungeonUIDispatcher")
  if DungeonUIDispatcher then
    DungeonUIDispatcher:UnRegisterEvent(DungeonUIDispatcher.EventEnum.ShowDungeonSettlementUI)
    DungeonUIDispatcher:UnRegisterEvent(DungeonUIDispatcher.EventEnum.CloseDungeonSettlementUI)
    _SP.Logger.Log("SM_Common_GameDungeonUI: _unregisterDungeonUIDispatcher Success")
  end
end

function SM_Common_GameDungeonUI:TryExitBattleEndAnimationSystem()
  self:GetSubModuleSystem("DungeonsFightUI"):TryExitBattleEndAnimationSystem()
end

return SM_Common_GameDungeonUI
