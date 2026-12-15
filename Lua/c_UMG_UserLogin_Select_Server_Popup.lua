local c_UMG_UserLogin_Select_Server_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local NormalizeId = require("Global/GlobalSystem/VersionSystem/ServerSelectionData").NormalizeId
local DirState = require("Global/GlobalSystem/VersionSystem/ServerSelectionData").DirState
local RecommendTextID = 1010310011

function c_UMG_UserLogin_Select_Server_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Btn_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Btn_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_Decision_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_Decision_TextBlock_Title_Text", 1010310001)
  self:SetWidgetLuaBindingLocalizedText("UMG_Btn_Btn_1_Text_Info_Text", 1010310003)
  self:SetWidgetLuaBindingLocalizedText("UMG_Btn_Btn_2_Text_Info_Text", 1010310002)
  self.WidgetBP.UMG_Btn.Btn_1.Key_Console:WBPSetText(self:ReplaceButtonIcon("Gamepad_FaceButton_Top"))
  self.WidgetBP.UMG_Btn.Btn_2.Key_Console:WBPSetText(self:ReplaceButtonIcon("Gamepad_FaceButton_Right"))
end

function c_UMG_UserLogin_Select_Server_Popup:OnUnInitialize()
end

function c_UMG_UserLogin_Select_Server_Popup:OnShow()
  self:RegisterUniFallView()
  self.SeverDataList = {}
  self.LastTimeSeverID = nil
  self.HistoryAccountToken = _SP.VersionUpdateManager:GetServerSelectionData():GetAccountToken()
  self.SelectSeverIndex = nil
  self.SelectIndex = nil
  self.ServerList = nil
  local loginSystem = self:GetLoginSystem()
  if loginSystem then
    loginSystem:EnsureServerRecommendation()
  end
  local SeverData = loginSystem and loginSystem:GetSelectServerInfo()
  self.SelectWorldId = SeverData and tonumber(SeverData.world_id)
  if loginSystem then
    self.ServerInfoReceivedHandle = loginSystem:RegisterDelServerInfoReceived(self, self.UpdateServerList)
    loginSystem:TrackServerSelect(_SP.TrackSystem.Config.SubCategoryType.Server_Select_Open, nil, "popup")
    loginSystem:RequestLastLoginServerInfo(self, self.UpdateLastTimeSever)
  end
end

function c_UMG_UserLogin_Select_Server_Popup:OnHidden()
  local loginSystem = self:GetLoginSystem()
  if loginSystem and self.ServerInfoReceivedHandle then
    loginSystem:UnregisterDelServerInfoReceived(self.ServerInfoReceivedHandle)
  end
  self.ServerInfoReceivedHandle = nil
  self:UnRegisterUniFallView()
end

function c_UMG_UserLogin_Select_Server_Popup:GetLoginSystem()
  local loginV1 = self:GetOtherSubModule("LoginV1")
  return loginV1 and loginV1.SubSystems and loginV1.SubSystems.SystemV1 or nil
end

function c_UMG_UserLogin_Select_Server_Popup:UpdateServerList(serverList, bSucceed)
  if not bSucceed or type(serverList) ~= "table" then
    return
  end
  self.ServerList = serverList
  local data = _SP.VersionUpdateManager:GetServerSelectionData()
  if not data:IsAccountTokenCurrent(self.HistoryAccountToken) then
    self.HistoryAccountToken = data:GetAccountToken()
    self.LastTimeSeverID = nil
  end
  local loginSystem = self:GetLoginSystem()
  if loginSystem then
    loginSystem:RequestLastLoginServerInfo(self, self.UpdateLastTimeSever)
    return
  end
  self:TryUpdateWidgetServerList()
end

function c_UMG_UserLogin_Select_Server_Popup:UpdateLastTimeSever(lastTimeSeverID)
  self.LastTimeSeverID = tonumber(lastTimeSeverID) or -1
  self:TryUpdateWidgetServerList()
end

function c_UMG_UserLogin_Select_Server_Popup:TryUpdateWidgetServerList()
  if not self.ServerList or not self.LastTimeSeverID then
    return
  end
  self.SeverDataList = {}
  self.SelectSeverIndex = nil
  self.SelectIndex = nil
  for index, serverInfo in ipairs(self.ServerList) do
    local worldId = NormalizeId(serverInfo.world_id)
    table.insert(self.SeverDataList, {
      SeverName = serverInfo.name,
      IsRecommend = serverInfo.bRecommend == true,
      RecommendSource = serverInfo.recommendSource,
      WorldId = tonumber(worldId),
      IsLastLogin = -1 ~= self.LastTimeSeverID and self.LastTimeSeverID == tonumber(worldId) and nil ~= serverInfo.roleLevel,
      ListIndex = index,
      RoleLevel = serverInfo.roleLevel,
      IsUnavailable = serverInfo.dirState == DirState.Unavailable,
      IsNoEntry = true == serverInfo.bNoEntry,
      IsBan = false
    })
  end
  table.sort(self.SeverDataList, self.SortSeverListData)
  for index, data in ipairs(self.SeverDataList) do
    if data.WorldId == self.SelectWorldId then
      self.SelectIndex = index
      self.SelectSeverIndex = index
      break
    end
  end
  self.WidgetBP.List_Server:BP_SetListItems(#self.SeverDataList)
end

function c_UMG_UserLogin_Select_Server_Popup:RegisterUniFallView()
  self:UnRegisterUniFallView()
  self.UniFallViewHand.Bind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Server.BP_OnEntryInitialized, self, self.OnUniFallViewInitialized)
  self.UniFallViewHand.UnBind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Server.BP_OnEntryReleased, self, self.OnUniFallViewReleased)
end

function c_UMG_UserLogin_Select_Server_Popup:UnRegisterUniFallView()
  if self.UniFallViewHand then
    if self.UniFallViewHand.Bind then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewHand.Bind)
    end
    if self.UniFallViewHand.UnBind then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewHand.UnBind)
    end
  end
  if self.BtnOnClickedHandle then
    for key, value in pairs(self.BtnOnClickedHandle) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
    end
  end
  self.BtnOnClickedHandle = {}
  if self.CheckClickHandle then
    for _, value in pairs(self.CheckClickHandle) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
    end
  end
  self.CheckClickHandle = {}
  self.UniFallViewHand = {}
end

function c_UMG_UserLogin_Select_Server_Popup:OnUniFallViewInitialized(_, Index, Widget)
  Index = Index + 1
  if Index > #self.SeverDataList then
    return
  end
  local SeverName = self.SeverDataList[Index].SeverName
  local IsRecommend = self.SeverDataList[Index].IsRecommend
  local RoleLevel = self.SeverDataList[Index].RoleLevel
  Widget.Txt_Server:SetText(SeverName)
  Widget.Txt_Recommend:SetText(self:GetTextUseID(RecommendTextID))
  Widget.Txt_Recommend:SetVisibility(IsRecommend and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  Widget.UMG_CheckBox:WBPSetActive(Index == self.SelectIndex)
  Widget:SetForbidden(self.SeverDataList[Index].IsUnavailable or self.SeverDataList[Index].IsNoEntry)
  Widget.Panel_Level:SetVisibility(RoleLevel and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  Widget.Switcher_Ban:SetActiveWidgetIndex(self.SeverDataList[Index].IsBan and 1 or 0)
  if RoleLevel then
    Widget.Txt_Level:SetText(self:GetTextUseID(1010310034, tostring(math.floor(RoleLevel))))
  end
  if self.BtnOnClickedHandle[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BtnOnClickedHandle[Index])
  end
  self.BtnOnClickedHandle[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Server.OnClicked, self, self.OnReleasedSeverBtn, Index)
end

function c_UMG_UserLogin_Select_Server_Popup:OnUniFallViewReleased(_, Index, Widget)
  Index = Index + 1
  if self.BtnOnClickedHandle[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BtnOnClickedHandle[Index])
    self.BtnOnClickedHandle[Index] = nil
  end
end

function c_UMG_UserLogin_Select_Server_Popup:OnReleasedSeverBtn(_, Index)
  local Data = self.SeverDataList[Index]
  if self.SelectIndex == Index or nil == Data then
    return
  end
  if Data.IsNoEntry then
    local loginSystem = self:GetLoginSystem()
    if loginSystem then
      loginSystem:ShowNoEntryToast()
    end
    return
  end
  if Data.IsUnavailable then
    self:ShowToastWidgetByID(1010000151)
    return
  end
  local Widget = self.WidgetBP.List_Server:GetEntryWidgetFromItem(Index - 1)
  if Widget then
    Widget.UMG_CheckBox:WBPSetActive(true)
  end
  if self.SelectIndex then
    local Widget = self.WidgetBP.List_Server:GetEntryWidgetFromItem(self.SelectIndex - 1)
    if Widget then
      Widget.UMG_CheckBox:WBPSetActive(false)
    end
  end
  self.SelectIndex = Index
  self.SelectWorldId = Data.WorldId
  local loginSystem = self:GetLoginSystem()
  if loginSystem then
    loginSystem:TrackServerSelect(_SP.TrackSystem.Config.SubCategoryType.Server_Select_Click, Data.WorldId, "popup")
  end
end

function c_UMG_UserLogin_Select_Server_Popup:BindEvent_UMG_Btn_Btn_1_ButtonClickedEvent()
  local Data = self.SelectIndex and self.SeverDataList[self.SelectIndex] or nil
  if nil == Data then
    self.ViewModel:CloseWidget("UMG_UserLogin_Select_Server_Popup")
    return
  end
  if _SP.CPPUtil.IsEarlyAccess() then
    self:ConfirmSelection()
    return
  end
  if self.SelectIndex == self.SelectSeverIndex or Data.IsRecommend or Data.RoleLevel then
    self:ConfirmSelection()
  else
    local PopupData = {
      SeverName = Data.SeverName,
      CallbackObject = self,
      ConfirmCallBack = self.ConfirmSelection
    }
    local Server_Popup = self.ViewModel:GetWidgetLuaObject("UMG_UserLogin_Best_Server_Popup")
    if Server_Popup then
      Server_Popup:SetSeverPopupData(PopupData)
    end
    self.ViewModel:OpenWidget("UMG_UserLogin_Best_Server_Popup")
  end
end

function c_UMG_UserLogin_Select_Server_Popup:ShowToastWidgetByID(trans_index)
  if self.Popup == nil then
    self.Popup = self:GetOtherSubModule("Popup")
  end
  if self.Popup == nil then
    _SP.Logger.LogError("SM_Common_CharacterTraining:ShowToastWidgetByID: Popup module not found")
    return
  end
  self.Popup:ShowToastWidgetByID(trans_index)
end

function c_UMG_UserLogin_Select_Server_Popup:BindEvent_UMG_Btn_Btn_2_ButtonClickedEvent()
  local loginSystem = self:GetLoginSystem()
  if loginSystem then
    local SeverWorldIdStr = self.SelectWorldId ~= nil and tostring(math.floor(self.SelectWorldId)) or nil
    loginSystem:TrackServerSelect(_SP.TrackSystem.Config.SubCategoryType.Server_Select_Cancel, SeverWorldIdStr, "popup")
  end
  self.ViewModel:CloseWidget("UMG_UserLogin_Select_Server_Popup")
end

function c_UMG_UserLogin_Select_Server_Popup:ConfirmSelection()
  local loginSystem = self:GetLoginSystem()
  if loginSystem and self.SelectWorldId ~= nil then
    local SeverWorldIdStr = tostring(math.floor(self.SelectWorldId))
    local index = loginSystem:FindServerIndexByWorldId(SeverWorldIdStr)
    if nil ~= index and loginSystem:SetSelectIndex(index) then
      loginSystem:TrackServerSelect(_SP.TrackSystem.Config.SubCategoryType.Server_Select_Confirm, SeverWorldIdStr, "popup")
    end
  end
  self.ViewModel:CloseWidget("UMG_UserLogin_Select_Server_Popup")
end

function c_UMG_UserLogin_Select_Server_Popup:GetTextUseID(TextID, ...)
  local Text = _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(TextID))
  for index, value in ipairs({
    ...
  }) do
    Text = string.gsub(Text, "{" .. index - 1 .. "}", tostring(value or ""))
  end
  return Text
end

function c_UMG_UserLogin_Select_Server_Popup:ReplaceButtonIcon(ButtonName)
  return "<img id=\"" .. tostring(ButtonName) .. "\"/>"
end

function c_UMG_UserLogin_Select_Server_Popup.SortSeverListData(a, b)
  local aLast = a.IsLastLogin == true
  local bLast = b.IsLastLogin == true
  if aLast ~= bLast then
    return aLast
  end
  local aLv = tonumber(a.RoleLevel)
  local bLv = tonumber(b.RoleLevel)
  local aHasLv = nil ~= aLv
  local bHasLv = nil ~= bLv
  if aHasLv ~= bHasLv then
    return aHasLv
  end
  if aHasLv and bHasLv then
    local aBan = true == a.IsBan
    local bBan = true == b.IsBan
    if aBan ~= bBan then
      return not aBan
    end
    if aLv ~= bLv then
      return aLv > bLv
    end
  end
  local aRecommend = true == a.IsRecommend
  local bRecommend = true == b.IsRecommend
  if aRecommend ~= bRecommend then
    return aRecommend
  end
  local aNoEntry = true == a.IsNoEntry
  local bNoEntry = true == b.IsNoEntry
  if aNoEntry ~= bNoEntry then
    return not aNoEntry
  end
  local aUnavailable = true == a.IsUnavailable
  local bUnavailable = true == b.IsUnavailable
  if aUnavailable ~= bUnavailable then
    return not aUnavailable
  end
  local aWorldId = tonumber(a.WorldId) or 0
  local bWorldId = tonumber(b.WorldId) or 0
  if aWorldId ~= bWorldId then
    return aWorldId > bWorldId
  end
  return (a.ListIndex or 0) < (b.ListIndex or 0)
end

return c_UMG_UserLogin_Select_Server_Popup
