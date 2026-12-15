local c_UMG_Login_ServerSelectV1 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local NormalizeId = require("Global/GlobalSystem/VersionSystem/ServerSelectionData").NormalizeId
local DirState = require("Global/GlobalSystem/VersionSystem/ServerSelectionData").DirState

function c_UMG_Login_ServerSelectV1:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ButtonCancel = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ButtonConfirm = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChooseServerText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.ListIndexMap = {}
  self.GetServerEnd = false
  self.SeverButtonClickHandle = {}
  self.ServerButtonHoveredHandle = {}
  self.SeverUniFallViewHandle_Initialized = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_SeverList.BP_OnEntryInitialized, self, self.OnRefreshServerList_Initialized)
  self.SeverUniFallViewHandle_EntryReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_SeverList.BP_OnEntryReleased, self, self.OnRefreshServerList_EntryReleased)
  self.loginSystem = self.ParentSubModule.SubSystems.SystemV1
end

function c_UMG_Login_ServerSelectV1:OnUnInitialize()
  for k, SeverButtonHandle in pairs(self.SeverButtonClickHandle) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(SeverButtonHandle)
    self.SeverButtonClickHandle[k] = nil
  end
  if self.SeverUniFallViewHandle_Initialized then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SeverUniFallViewHandle_Initialized)
    self.SeverUniFallViewHandle_Initialized = nil
  end
  if self.SeverUniFallViewHandle_EntryReleased then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SeverUniFallViewHandle_EntryReleased)
    self.SeverUniFallViewHandle_EntryReleased = nil
  end
end

function c_UMG_Login_ServerSelectV1:OnShow()
  _SP.SPUtil.ShowMouseCursor(true, self.WidgetName)
  self.WidgetBP.EditableText_ServerSearch:SetText("")
  self.selectIdx = self.loginSystem:GetSelectIndex()
  self.selectWorldId = self.loginSystem.SelectedWorldId
  self:SetWidgetLuaBindingLocalizedText("ButtonConfirm", 1010700007)
  self:SetWidgetLuaBindingLocalizedText("ButtonCancel", 1010700006)
  self:SetWidgetLuaBindingLocalizedText("ChooseServerText", 1010000027)
  local SysLoginV1 = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.SubSystems.SystemV1
  if SysLoginV1 then
    self.GetServerEnd = false
    self.bindId = SysLoginV1:RegisterDelServerInfoReceived(self, self.UpdateServerList)
    SysLoginV1:TrackServerSelect(_SP.TrackSystem.Config.SubCategoryType.Server_Select_Open, nil, "list")
  end
end

function c_UMG_Login_ServerSelectV1:EditableText_ServerSearch_OnTextChanged(str, commitMethod)
  local __commitMethod = commitMethod
  if self.loginSystem:GetServerInfoList() ~= self.allServerInfo then
    self.allServerInfo = self.loginSystem:GetServerInfoList()
  end
  local NewServerList = {}
  for k, v in pairs(self.allServerInfo) do
    if string.find(v.name, str) ~= nil then
      table.insert(NewServerList, v)
    end
  end
  self:UpdateServerList(NewServerList, true)
end

function c_UMG_Login_ServerSelectV1:UpdateServerList(serverList, bSucceed)
  self.GetServerEnd = bSucceed
  if not bSucceed then
    return
  end
  for k, SeverButtonHandle in pairs(self.SeverButtonClickHandle) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(SeverButtonHandle)
    self.SeverButtonClickHandle[k] = nil
  end
  for k, ServerButtonHoveredHandle_ in pairs(self.ServerButtonHoveredHandle) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(ServerButtonHoveredHandle_)
    self.ServerButtonHoveredHandle[k] = nil
  end
  self.ListIndexMap = {}
  local highlightIdx = self.loginSystem:FindServerIndexByWorldId(self.selectWorldId)
  if nil ~= highlightIdx then
    self.selectIdx = highlightIdx
  end
  self.serverInfoList = serverList
  self.WidgetBP.UniFallView_SeverList:BP_SetListItems(self:GetTableLen(self.serverInfoList))
end

function c_UMG_Login_ServerSelectV1:GetTableLen(T)
  local len = 0
  for i, v in pairs(T) do
    if nil ~= v then
      len = len + 1
    end
  end
  return len
end

function c_UMG_Login_ServerSelectV1:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
      self:Button_Cancel_OnClicked()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A then
      self:Button_Confirm_OnClicked()
      return true
    end
  end
  return false
end

function c_UMG_Login_ServerSelectV1:OnRefreshServerList_Initialized(DelegateID, Index, Widget)
  local ServerData = self.serverInfoList[Index + 1]
  Widget.TextBlock_SeverName:SetText(ServerData.name)
  local ServerIndex = self.loginSystem:FindServerIndexByWorldId(NormalizeId(ServerData.world_id)) or self:GetServerIndexByServerName(ServerData.name)
  self.ListIndexMap[ServerIndex] = Index
  if ServerIndex == self.selectIdx then
    Widget.WidgetSwitcher_Server:SetActiveWidgetIndex(0)
  else
    Widget.WidgetSwitcher_Server:SetActiveWidgetIndex(1)
  end
  self.SeverButtonClickHandle[ServerIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Server.OnClicked, self, self.OnClickedServerItem, ServerIndex, ServerData.name)
  self.ServerButtonHoveredHandle[ServerIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Server.OnHovered, self, self.OnHoveredServerItem, ServerIndex)
end

function c_UMG_Login_ServerSelectV1:OnRefreshServerList_EntryReleased(DelegateID, DataIndex, Widget)
  if self.SeverButtonClickHandle[DataIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SeverButtonClickHandle[DataIndex])
    self.SeverButtonClickHandle[DataIndex] = nil
  end
  if self.ServerButtonHoveredHandle[DataIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ServerButtonHoveredHandle[DataIndex])
    self.ServerButtonHoveredHandle[DataIndex] = nil
  end
end

function c_UMG_Login_ServerSelectV1:OnHidden()
  _SP.SPUtil.ShowMouseCursor(false, self.WidgetName)
  local SysLoginV1 = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.SubSystems.SystemV1
  if SysLoginV1 and self.bindId then
    SysLoginV1:UnregisterDelServerInfoReceived(self.bindId)
  end
end

function c_UMG_Login_ServerSelectV1:Button_Confirm_OnClicked()
  local index = self.loginSystem:FindServerIndexByWorldId(self.selectWorldId)
  if self.GetServerEnd and nil ~= index and (index ~= self.loginSystem:GetSelectIndex() or nil == self.loginSystem.Selection.playerChoiceId) and self.loginSystem:SetSelectIndex(index) then
    self.loginSystem:TrackServerSelect(_SP.TrackSystem.Config.SubCategoryType.Server_Select_Confirm, self.selectWorldId, "list")
  end
  self.ViewModel:CloseWidget("UMG_Login_ServerSelect")
end

function c_UMG_Login_ServerSelectV1:Button_Close_OnClicked()
  self.loginSystem:TrackServerSelect(_SP.TrackSystem.Config.SubCategoryType.Server_Select_Cancel, self.selectWorldId, "list")
  self.ViewModel:CloseWidget("UMG_Login_ServerSelect")
end

function c_UMG_Login_ServerSelectV1:Button_Cancel_OnClicked()
  self.loginSystem:TrackServerSelect(_SP.TrackSystem.Config.SubCategoryType.Server_Select_Cancel, self.selectWorldId, "list")
  self.ViewModel:CloseWidget("UMG_Login_ServerSelect")
end

function c_UMG_Login_ServerSelectV1:GetServerIndexByServerName(ServerName)
  local ServerIndex = 1
  local allServerList = self.loginSystem:GetServerInfoList()
  for k, v in pairs(allServerList) do
    if v.name == ServerName then
      ServerIndex = k
    end
  end
  return ServerIndex
end

function c_UMG_Login_ServerSelectV1:OnClickedServerItem(ObjectID, idx, ServerName)
  local serverInfo = idx and self.loginSystem:GetServerInfo(idx) or nil
  if nil ~= serverInfo and serverInfo.dirState == DirState.Unavailable then
    return
  end
  if self.loginSystem:IsNoEntry(serverInfo) then
    self.loginSystem:ShowNoEntryToast()
    return
  end
  if self.selectIdx == idx or not idx then
    if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
      self:Button_Confirm_OnClicked()
      return
    end
    return
  end
  if self.selectIdx and self.ListIndexMap[self.selectIdx] then
    local Widget = self.WidgetBP.UniFallView_SeverList:GetEntryWidgetFromItem(self.ListIndexMap[self.selectIdx])
    if Widget then
      Widget.WidgetSwitcher_Server:SetActiveWidgetIndex(1)
    end
  end
  self.selectIdx = idx
  self.selectWorldId = serverInfo and NormalizeId(serverInfo.world_id) or nil
  self.loginSystem:TrackServerSelect(_SP.TrackSystem.Config.SubCategoryType.Server_Select_Click, self.selectWorldId, "list")
  local Widget = self.WidgetBP.UniFallView_SeverList:GetEntryWidgetFromItem(self.ListIndexMap[self.selectIdx])
  if Widget then
    Widget.WidgetSwitcher_Server:SetActiveWidgetIndex(0)
  end
end

function c_UMG_Login_ServerSelectV1:OnHoveredServerItem(ObjectID, idx)
  if 1 == _SP.GameSettingSystem:GetCurrentInputDevice() or self.selectIdx == idx then
    return
  end
  self:OnClickedServerItem(ObjectID, idx)
end

return c_UMG_Login_ServerSelectV1
