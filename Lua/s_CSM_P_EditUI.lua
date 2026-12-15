local s_CSM_P_EditUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_P_EditUI:OnConstruct()
  self._tab_index = 1
  self._select_item_id = nil
  self._change_flow = nil
  self._change_tab_key = nil
  self._change_item_id = nil
  self._change_request_finished_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_P_EditUI:OnInitialize()
  self._handle_proxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.ProfileEditUI,
    WidgetName = "UMG_Profile_Personalized_Popup"
  })
  self:_BuildChangeFlow()
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  local Socialization = self.ParentSubModule.Socialization
  if nil ~= Socialization then
    self._head_icon_changed_bind_id = Socialization:RegisterPlayerHeadIconChangedDelegate(self, self._OnPlayerElementChanged, "HeadIcon")
    self._head_frame_changed_bind_id = Socialization:RegisterPlayerHeadFrameChangedDelegate(self, self._OnPlayerElementChanged, "HeadFrame")
    self._title_changed_bind_id = Socialization:RegisterPlayerTitleChangedDelegate(self, self._OnPlayerElementChanged, "Title")
    self._decoration_changed_bind_id = Socialization:RegisterPlayerDecorationChangedDelegate(self, self._OnPlayerElementChanged, "Decoration")
  end
end

function s_CSM_P_EditUI:OnUnInitialize()
  local Socialization = self.ParentSubModule.Socialization
  if nil ~= Socialization then
    if nil ~= self._head_icon_changed_bind_id then
      Socialization:UnRegisterPlayerHeadIconChangedDelegate(self._head_icon_changed_bind_id)
      self._head_icon_changed_bind_id = nil
    end
    if nil ~= self._head_frame_changed_bind_id then
      Socialization:UnRegisterPlayerHeadFrameChangedDelegate(self._head_frame_changed_bind_id)
      self._head_frame_changed_bind_id = nil
    end
    if nil ~= self._title_changed_bind_id then
      Socialization:UnRegisterPlayerTitleChangedDelegate(self._title_changed_bind_id)
      self._title_changed_bind_id = nil
    end
    if nil ~= self._decoration_changed_bind_id then
      Socialization:UnRegisterPlayerDecorationChangedDelegate(self._decoration_changed_bind_id)
      self._decoration_changed_bind_id = nil
    end
  end
  if nil ~= self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  if nil ~= self._change_flow then
    self._change_flow:OnFlowFinish("s_CSM_P_EditUI:OnUnInitialize")
  end
  if nil ~= self._change_request_finished_delegate then
    self._change_request_finished_delegate:RemoveAll()
    self._change_request_finished_delegate = nil
  end
end

function s_CSM_P_EditUI:OnCoreTick(DeltaTime)
  if self._change_flow ~= nil then
    self._change_flow:Tick(DeltaTime)
  end
end

function s_CSM_P_EditUI:OnSystemFunctionActive(Params, SystemFunctionType)
  if Params.SwitcherParams ~= nil then
    self._tab_index = Params.SwitcherParams.TabIndex
  elseif nil ~= Params.ActiveParams.ProfileEditUI and type(Params.ActiveParams.ProfileEditUI.TabIndex) == "number" and Params.ActiveParams.ProfileEditUI.TabIndex >= 1 and Params.ActiveParams.ProfileEditUI.TabIndex <= _SP.SPUtil.CountTableNum(self.ParentSubModule.SubModuleConfig.EditTabList) then
    self._tab_index = Params.ActiveParams.ProfileEditUI.TabIndex
  end
  s_CSM_P_EditUI.Super.OnSystemFunctionActive(self, Params, SystemFunctionType)
end

function s_CSM_P_EditUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  if self._handle_proxy:IsSwitcherParamsValuable() then
    local SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType
    local profile_edit_ui = SystemFunctionType.ProfileEditUI
    self._handle_proxy:SetSwitcherParams(profile_edit_ui, {
      TabIndex = self._tab_index
    })
  end
  self._tab_index = 1
  self._select_item_id = nil
  s_CSM_P_EditUI.Super.OnSystemFunctionDeActive(self, Params, SystemFunctionType)
end

function s_CSM_P_EditUI:TryExitSystem()
  return self._handle_proxy:TryExitSystem(self._handle_proxy.SwitchHandle.Context.DeActiveReason, self._handle_proxy.SwitchHandle.Context.DeActiveParams)
end

function s_CSM_P_EditUI:_BuildChangeFlow()
  self._change_flow = require("Util/BusinessUtil/BusinessFlow").New("ProfileEditChangeFlow")
  self._change_flow:RegisterStep("SendRequest", self, self._ChangeFlow_SendRequest, 10)
  self._change_flow:RegisterStepTimeout("SendRequest", self._ChangeFlow_SendRequest_Timeout)
  self._change_flow:RegisterStep("ShowSuccessToast", self, self._ChangeFlow_ShowSuccessToast)
  self._change_flow:RegisterFinal(self, self._ChangeFlow_Final)
end

function s_CSM_P_EditUI:_ChangeFlow_SendRequest(flow, step_name, action_name, tab_key, item_id)
  self._change_tab_key = tab_key
  self._change_item_id = item_id
  local bSent = false
  if "HeadIcon" == tab_key then
    bSent = self:Request_ChangeHeadIcon(item_id)
  elseif "HeadFrame" == tab_key then
    bSent = self:Request_ChangeHeadFrame(item_id)
  elseif "Title" == tab_key then
    bSent = self:Request_ChangeTitle(item_id)
  elseif "Decoration" == tab_key then
    bSent = self:Request_ChangeDecoration(item_id)
  end
  if not bSent then
    flow:OnFlowFinish("Send request failed")
  end
end

function s_CSM_P_EditUI:_ChangeFlow_SendRequest_Timeout(flow, step_name, action_name, tab_key, item_id)
  _SP.Logger.LogError("s_CSM_P_EditUI:_ChangeFlow_SendRequest_Timeout: tab_key=%s, item_id=%s", tostring(tab_key), tostring(item_id))
  flow:OnFlowFinish("ResponseTimeout")
end

function s_CSM_P_EditUI:_ChangeFlow_ShowSuccessToast(flow, step_name, action_name, tab_key, item_id)
  self:ShowChangeSuccessToast()
  flow:OnStepActionFinish(step_name, action_name)
end

function s_CSM_P_EditUI:_ChangeFlow_Final(flow, step_name, action_name, tab_key, item_id)
  self._change_tab_key = nil
  self._change_item_id = nil
  self._change_request_finished_delegate:Broadcast()
  flow:OnStepActionFinish(step_name, action_name)
end

function s_CSM_P_EditUI:GetTabIndex()
  return self._tab_index
end

function s_CSM_P_EditUI:SetTabIndex(tab_index)
  if type(tab_index) ~= "number" or tab_index < 1 or tab_index > _SP.SPUtil.CountTableNum(self.ParentSubModule.SubModuleConfig.EditTabList) then
    return false
  end
  if self._tab_index == tab_index then
    return false
  end
  self._tab_index = tab_index
  return true
end

function s_CSM_P_EditUI:GetSelectItemID()
  return self._select_item_id
end

function s_CSM_P_EditUI:SetSelectItemID(select_item_id)
  self._select_item_id = select_item_id
end

function s_CSM_P_EditUI:OpenPreviewUI()
  if type(self._select_item_id) ~= "number" or self._select_item_id <= 0 then
    _SP.Logger.LogWarn("[s_CSM_P_EditUI:OpenPreviewUI] no item selected")
    return false
  end
  _SP.SystemFunctionController:SwitchGroupByUserOperation("ProfilePreviewUI", {
    ItemID = self._select_item_id
  })
  return true
end

function s_CSM_P_EditUI:GetCurLockText()
  local tab_key = self:GetCurrentTabKey()
  if "HeadIcon" == tab_key then
    return self:localizationTextByKey("UnlockedHeadIconCount")
  elseif "HeadFrame" == tab_key then
    return self:localizationTextByKey("UnlockedHeadFrameCount")
  elseif "Title" == tab_key then
    return self:localizationTextByKey("UnlockedTitleCount")
  elseif "Decoration" == tab_key then
    return self:localizationTextByKey("UnlockedDecorationCount")
  end
  return nil
end

function s_CSM_P_EditUI:GetCurrentTabConfig()
  local EditTabList = self.ParentSubModule.SubModuleConfig.EditTabList
  return EditTabList and EditTabList[self._tab_index] or nil
end

function s_CSM_P_EditUI:GetCurrentTabKey()
  local TabConfig = self:GetCurrentTabConfig()
  return TabConfig and TabConfig.TabKey or nil
end

function s_CSM_P_EditUI:GetEquippedItemID()
  local TabKey = self:GetCurrentTabKey()
  if "HeadFrame" == TabKey then
    return self:GetPlayerHeadFrameID()
  elseif "HeadIcon" == TabKey then
    return self:GetPlayerHeadIconID()
  elseif "Title" == TabKey then
    return self:GetPlayerTitleID()
  elseif "Decoration" == TabKey then
    return self:GetPlayerDecorationID()
  end
  return nil
end

function s_CSM_P_EditUI:GetRowByCurrentTab(item_id)
  if type(item_id) ~= "number" or item_id <= 0 then
    return nil
  end
  local TabConfig = self:GetCurrentTabConfig()
  if nil == TabConfig or nil == TabConfig.TableType then
    return nil
  end
  return _SP.DataManager:GetTableRowByID(TabConfig.TableType, item_id)
end

function s_CSM_P_EditUI:GetEquippedRowByTabKey(tab_key)
  local item_id
  if "HeadFrame" == tab_key then
    item_id = self:GetPlayerHeadFrameID()
  elseif "HeadIcon" == tab_key then
    item_id = self:GetPlayerHeadIconID()
  elseif "Title" == tab_key then
    item_id = self:GetPlayerTitleID()
  elseif "Decoration" == tab_key then
    item_id = self:GetPlayerDecorationID()
  end
  if nil == item_id or type(item_id) ~= "number" or item_id <= 0 then
    return nil
  end
  local EditTabList = self.ParentSubModule.SubModuleConfig.EditTabList
  if nil == EditTabList then
    return nil
  end
  for _, TabConfig in pairs(EditTabList) do
    if TabConfig.TabKey == tab_key and nil ~= TabConfig.TableType then
      return _SP.DataManager:GetTableRowByID(TabConfig.TableType, item_id)
    end
  end
  return nil
end

function s_CSM_P_EditUI:IsCurrentEquipped(Row)
  if nil == Row then
    return false
  end
  local TabKey = self:GetCurrentTabKey()
  if "HeadFrame" == TabKey then
    return self:GetPlayerHeadFrameID() == Row.ID
  elseif "HeadIcon" == TabKey then
    return self:GetPlayerHeadIconID() == Row.ID
  elseif "Title" == TabKey then
    return self:GetPlayerTitleID() == Row.ID
  elseif "Decoration" == TabKey then
    return self:GetPlayerDecorationID() == Row.ID
  end
  return false
end

function s_CSM_P_EditUI:IsCurrentTabElementUnlocked(Row)
  if nil == Row then
    return false
  end
  local TabKey = self:GetCurrentTabKey()
  if "HeadFrame" == TabKey then
    return self:IsPlayerHeadFrameUnlocked(Row.ID) == true
  elseif "HeadIcon" == TabKey then
    return true == self:IsPlayerHeadIconUnlocked(Row.ID)
  elseif "Title" == TabKey then
    return true == self:IsPlayerTitleUnlocked(Row.ID)
  elseif "Decoration" == TabKey then
    return true == self:IsPlayerDecorationUnlocked(Row.ID)
  end
  return false
end

function s_CSM_P_EditUI:GetEntrySortTier(Row)
  if nil == Row then
    return 2
  end
  if self:IsCurrentEquipped(Row) then
    return 0
  end
  if self:IsCurrentTabElementUnlocked(Row) then
    return 1
  end
  return 2
end

function s_CSM_P_EditUI:SortEntryList(RowList)
  if type(RowList) ~= "table" then
    return
  end
  table.sort(RowList, function(a, b)
    local TierA = self:GetEntrySortTier(a)
    local TierB = self:GetEntrySortTier(b)
    if TierA ~= TierB then
      return TierA < TierB
    end
    local OrderA = a.Order or 0
    local OrderB = b.Order or 0
    if OrderA ~= OrderB then
      return OrderA < OrderB
    end
    return (a.ID or 0) < (b.ID or 0)
  end)
end

function s_CSM_P_EditUI:BuildCurrentTabRowList()
  local TabConfig = self:GetCurrentTabConfig()
  if nil == TabConfig or nil == TabConfig.TableType then
    return {}
  end
  local Table = _SP.DataManager:GetTable(TabConfig.TableType)
  if type(Table) ~= "table" then
    return {}
  end
  local localIndex = 0
  local RowList = {}
  for _, Row in pairs(Table) do
    if type(Row) == "table" and type(Row.ID) == "number" then
      local NotPassShowStrategy = not self:IsCurrentTabElementUnlocked(Row) and Row.ShowStrategy == _SP.DataManager.DataEnumTypeConfig.ProfileElementShowStrategy.Unlock
      if not NotPassShowStrategy then
        RowList[localIndex + 1] = Row
        localIndex = localIndex + 1
      end
    end
  end
  self:SortEntryList(RowList)
  return RowList
end

function s_CSM_P_EditUI:_OnPlayerElementChanged(new_value, old_value, tab_key)
  if self._change_flow ~= nil and self._change_flow:IsCurrentStep("SendRequest") and self._change_tab_key == tab_key then
    self._change_flow:OnStepFinish("SendRequest")
  end
end

function s_CSM_P_EditUI:Request_ChangeElement(tab_key, item_id)
  if self._change_flow == nil or self._change_flow:IsRunning() then
    return false
  end
  return self._change_flow:Execute(tab_key, item_id)
end

function s_CSM_P_EditUI:IsChangeRequestInFlight()
  return self._change_flow ~= nil and self._change_flow:IsRunning()
end

function s_CSM_P_EditUI:RegisterChangeRequestFinishedDelegate(lua_object, callback, ...)
  return self._change_request_finished_delegate:Register(lua_object, callback, ...)
end

function s_CSM_P_EditUI:UnRegisterChangeRequestFinishedDelegate(bind_id)
  self._change_request_finished_delegate:UnRegister(bind_id)
end

function s_CSM_P_EditUI:ShowChangeSuccessToast()
  local tab_key = self._change_tab_key
  local toast_key
  if "Title" == tab_key and 0 == self._change_item_id then
    toast_key = "TitleUnequipToast"
  elseif nil ~= tab_key then
    toast_key = tab_key .. "SuccessToast"
  end
  local successToastID = toast_key and self:localizationTextIDByKey(toast_key) or nil
  if nil == successToastID or successToastID <= 0 then
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  if nil == Popup then
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  if nil ~= PopupSystem then
    PopupSystem:ShowToastWidgetByID(successToastID)
  end
end

function s_CSM_P_EditUI:GetPlayerUID()
  return self.ParentSubModule.Socialization:GetPlayerUID()
end

function s_CSM_P_EditUI:GetPlayerHeadIconID()
  return self.ParentSubModule.Socialization:GetPlayerHeadIconID()
end

function s_CSM_P_EditUI:GetPlayerHeadFrameID()
  return self.ParentSubModule.Socialization:GetPlayerHeadFrameID()
end

function s_CSM_P_EditUI:GetPlayerTitleID()
  return self.ParentSubModule.Socialization:GetPlayerTitleID()
end

function s_CSM_P_EditUI:GetPlayerDecorationID()
  return self.ParentSubModule.Socialization:GetPlayerDecorationID()
end

function s_CSM_P_EditUI:GetPlayerLevel()
  local Socialization = self.ParentSubModule.Socialization
  return nil ~= Socialization and Socialization:GetPlayerLevel() or 0
end

function s_CSM_P_EditUI:IsPlayerHeadIconUnlocked(head_icon_id)
  return self.ParentSubModule.Socialization:IsPlayerHeadIconUnlocked(head_icon_id)
end

function s_CSM_P_EditUI:IsPlayerHeadFrameUnlocked(head_frame_id)
  return self.ParentSubModule.Socialization:IsPlayerHeadFrameUnlocked(head_frame_id)
end

function s_CSM_P_EditUI:IsPlayerTitleUnlocked(title_id)
  return self.ParentSubModule.Socialization:IsPlayerTitleUnlocked(title_id)
end

function s_CSM_P_EditUI:IsPlayerDecorationUnlocked(decoration_id)
  return self.ParentSubModule.Socialization:IsPlayerDecorationUnlocked(decoration_id)
end

function s_CSM_P_EditUI:RegisterPlayerHeadIconUnlockedDelegate(lua_object, callback)
  return self.ParentSubModule.Socialization:RegisterPlayerHeadIconUnlockedDelegate(lua_object, callback)
end

function s_CSM_P_EditUI:RegisterPlayerHeadFrameUnlockedDelegate(lua_object, callback)
  return self.ParentSubModule.Socialization:RegisterPlayerHeadFrameUnlockedDelegate(lua_object, callback)
end

function s_CSM_P_EditUI:RegisterPlayerTitleUnlockedDelegate(lua_object, callback)
  return self.ParentSubModule.Socialization:RegisterPlayerTitleUnlockedDelegate(lua_object, callback)
end

function s_CSM_P_EditUI:RegisterPlayerDecorationUnlockedDelegate(lua_object, callback)
  return self.ParentSubModule.Socialization:RegisterPlayerDecorationUnlockedDelegate(lua_object, callback)
end

function s_CSM_P_EditUI:UnRegisterPlayerHeadIconUnlockedDelegate(bind_id)
  self.ParentSubModule.Socialization:UnRegisterPlayerHeadIconUnlockedDelegate(bind_id)
end

function s_CSM_P_EditUI:UnRegisterPlayerHeadFrameUnlockedDelegate(bind_id)
  self.ParentSubModule.Socialization:UnRegisterPlayerHeadFrameUnlockedDelegate(bind_id)
end

function s_CSM_P_EditUI:UnRegisterPlayerTitleUnlockedDelegate(bind_id)
  self.ParentSubModule.Socialization:UnRegisterPlayerTitleUnlockedDelegate(bind_id)
end

function s_CSM_P_EditUI:UnRegisterPlayerDecorationUnlockedDelegate(bind_id)
  self.ParentSubModule.Socialization:UnRegisterPlayerDecorationUnlockedDelegate(bind_id)
end

function s_CSM_P_EditUI:Request_ChangeHeadIcon(head_icon_id, local_resp)
  local Socialization = self.ParentSubModule.Socialization
  return nil ~= Socialization and Socialization:Request_ChangeHeadIcon(head_icon_id, local_resp) or false
end

function s_CSM_P_EditUI:Request_ChangeHeadFrame(head_frame_id, local_resp)
  local isUnLock = self.ParentSubModule.Socialization:IsPlayerHeadFrameUnlocked(head_frame_id)
  local Socialization = self.ParentSubModule.Socialization
  return nil ~= Socialization and Socialization:Request_ChangeHeadFrame(head_frame_id, local_resp) or false
end

function s_CSM_P_EditUI:Request_ChangeTitle(title_id, local_resp)
  local Socialization = self.ParentSubModule.Socialization
  return nil ~= Socialization and Socialization:Request_ChangeTitle(title_id, local_resp) or false
end

function s_CSM_P_EditUI:Request_ChangeDecoration(decoration_id, local_resp)
  local Socialization = self.ParentSubModule.Socialization
  return nil ~= Socialization and Socialization:Request_ChangeDecoration(decoration_id, local_resp) or false
end

function s_CSM_P_EditUI:localizationTextIDByKey(key)
  local EditText = self.ParentSubModule.SubModuleConfig.EditLocalizationText
  return EditText and EditText[key] or nil
end

function s_CSM_P_EditUI:localizationTextByKey(key)
  local trans_index = self:localizationTextIDByKey(key)
  return nil ~= trans_index and _SP.MultiLanguageManager:GetLanguageTransData(trans_index) or nil
end

return s_CSM_P_EditUI
