local s_CSM_IntelCenter_EntranceUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_IntelCenter_EntranceUI:OnConstruct(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.IntelCenterUI,
    AudioID = 0
  })
  self.Data_Module = self:GetOtherSubModule("IntelCenter")
  if self.Data_Module ~= nil then
    local IntelCenterResponse = self.Data_Module:Req_IntelCenterInfo()
    if not IntelCenterResponse then
      self:TryExitSystem()
      return
    end
  end
  self.bKeepMainUI = false
  self.bIsFirstOpen = false
end

function s_CSM_IntelCenter_EntranceUI:OnInitialize(waitingList)
  self:InitData()
  if self.Data_Module then
    self.OnIntelUpgradeRspDelegateID = self.Data_Module:RegisterIntelUpgradeRspDelegate(self, self.OnIntelUpgradeResponse)
  end
end

function s_CSM_IntelCenter_EntranceUI:OnUnInitialize()
  if self.OnIntelUpgradeRspDelegateID then
    self.Data_Module:UnRegisterIntelUpgradeRspDelegate(self.OnIntelUpgradeRspDelegateID)
    self.OnIntelUpgradeRspDelegateID = nil
  end
end

function s_CSM_IntelCenter_EntranceUI:OnSystemFunctionActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  self.bKeepMainUI = false
  self.bIsFirstOpen = self.SwitcherHandle:IsFirstActivating()
  self.ParentSubModule:OpenWidget("UMG_Intelligence_Center_Entrance")
end

function s_CSM_IntelCenter_EntranceUI:OnSystemFunctionDeActive(Params)
  for _, widget_panel in ipairs(self.ParentSubModule.SubModuleConfig.WidgetPanelList) do
    self.ParentSubModule:CloseWidget(widget_panel.WidgetName)
  end
end

function s_CSM_IntelCenter_EntranceUI:OnSystemFunctionLoad(Params, WaitingList)
end

function s_CSM_IntelCenter_EntranceUI:OnSystemFunctionUnLoad(Params)
end

function s_CSM_IntelCenter_EntranceUI:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function s_CSM_IntelCenter_EntranceUI:InitData()
  self.IntelUpgradeResponseData = nil
end

function s_CSM_IntelCenter_EntranceUI:OnIntelUpgradeResponse(msg)
  self.IntelUpgradeResponseData = msg
  self.ParentSubModule:OpenWidget("UMG_Intelligence_Center_Upgrade")
end

function s_CSM_IntelCenter_EntranceUI:GetIntelUpgradeResponseData()
  return self.IntelUpgradeResponseData
end

function s_CSM_IntelCenter_EntranceUI:GetIntelLevel()
  return self.Data_Module:GetIntelLevel()
end

function s_CSM_IntelCenter_EntranceUI:_ExecuteIntelCenterJump(name)
  local jump_id = math.tointeger(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_IntelCenterConfig, name))
  if nil == jump_id then
    _SP.Logger.LogCfgError("C_IntelCenterConfig", name, nil, "s_CSM_IntelCenter_EntranceUI:_ExecuteIntelCenterJump: Key %s not found in C_IntelCenterConfig !", tostring(name))
    return
  end
  local switch_reason = _SP.SystemFunctionController.Config.SwitchReason.UserOperation
  _SP.SystemFunctionController:ExecuteSystemJump(jump_id, switch_reason)
end

function s_CSM_IntelCenter_EntranceUI:EnterGameMainUI()
  self:_ExecuteIntelCenterJump("GameplayEntryJumpID")
end

function s_CSM_IntelCenter_EntranceUI:SetbKeepMainUI(IsTrue)
  self.bKeepMainUI = IsTrue
end

function s_CSM_IntelCenter_EntranceUI:GetbKeepMainUI()
  return self.bKeepMainUI
end

function s_CSM_IntelCenter_EntranceUI:EnterCharacterNetworkUI()
  self.ParentSubModule:ShowToastWidgetByID(1890000142)
end

function s_CSM_IntelCenter_EntranceUI:EnterIntelRealtyUI()
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("IntelCenter")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Intel_Information_Management, config.SubCategoryType.Intel_Information_Management_Enter, event_data)
  self:_ExecuteIntelCenterJump("RealtyJumpID")
end

function s_CSM_IntelCenter_EntranceUI:EnterIntelShopUI()
  self:_ExecuteIntelCenterJump("ShopJumpID")
end

function s_CSM_IntelCenter_EntranceUI:OpenLevelRewardUI()
  local IntelUpgradeResult = self.Data_Module:Req_IntelUpgrade()
  if not IntelUpgradeResult then
    self.ViewModel:OpenWidget("UMG_Intelligence_Center_Reward_Preview")
  end
end

return s_CSM_IntelCenter_EntranceUI
