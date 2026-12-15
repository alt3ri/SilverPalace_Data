local s_CSM_CUI_ChatMainUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
local WIDGET_NAME = "UMG_Chat_Main"
local INIT_DATA_CONFIG = {
  {
    Key = "Chat_PlayerProfile",
    Ready = "OnPlayerProfileReady",
    Type = "Profile"
  },
  {
    Key = "Friend_FriendList",
    Type = "FriendPending",
    Request = "Request_FriendList"
  },
  {
    Key = "Chat_ChatConversationList",
    Ready = "OnChatConversationListReady",
    Register = "RegisterOnChatConversationListChangedDelegate",
    UnRegister = "UnRegisterOnChatConversationListChangedDelegate",
    Request = "Request_ChatConversationList"
  }
}
local INIT_DATA_CONFIG_BY_KEY = {}
for _, Config in ipairs(INIT_DATA_CONFIG) do
  INIT_DATA_CONFIG_BY_KEY[Config.Key] = Config
end

function s_CSM_CUI_ChatMainUI:OnConstruct(WaitingList)
  self.IsDisConnected = false
  self.bReconnectConversationListPending = false
  self._ReconnectSelectedPeerRoleID = nil
  self._ConversationListChangedBindID = nil
  self.SelectedPeerRoleID = nil
  self.SelectedPeerRoleIndex = nil
  self.EmojiPackList = {}
  self.EmojiByPackID = {}
  self.OnChatConversationSelected = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnChatConnectionUnavailable = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.NetHandler_NetDisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnDisConnected)
  self.NetHandler_NetReconnecting = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.Reconnecting, self, self.OnDisConnected)
  self.NetHandler_NetEstablished = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablished)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.ChatUI,
    WidgetName = WIDGET_NAME
  })
end

function s_CSM_CUI_ChatMainUI:GetSelectedPeerRoleID()
  return self.SelectedPeerRoleID
end

function s_CSM_CUI_ChatMainUI:SelectConversation(PeerRoleID, bBroadcast, ListIndex)
  local NewPeerRoleID = tonumber(PeerRoleID)
  if nil == NewPeerRoleID or NewPeerRoleID <= 0 then
    NewPeerRoleID = nil
  else
    NewPeerRoleID = math.floor(NewPeerRoleID)
  end
  local OldPeerRoleID = self.SelectedPeerRoleID
  if OldPeerRoleID == NewPeerRoleID then
    if nil ~= ListIndex then
      self.SelectedPeerRoleIndex = tonumber(ListIndex)
    end
    return
  end
  self.SelectedPeerRoleID = NewPeerRoleID
  if self.IsDisConnected then
    self._ReconnectSelectedPeerRoleID = NewPeerRoleID
  end
  if nil == NewPeerRoleID then
    self.SelectedPeerRoleIndex = nil
  elseif nil ~= ListIndex then
    self.SelectedPeerRoleIndex = tonumber(ListIndex)
  end
  if false == bBroadcast then
    return
  end
  self:BroadcastSelectedConversation(OldPeerRoleID, NewPeerRoleID)
end

function s_CSM_CUI_ChatMainUI:EnsureDefaultSelectedConversation(ConversationList, bInit)
  if type(ConversationList) ~= "table" or #ConversationList <= 0 then
    local OldPeerRoleID = self.SelectedPeerRoleID
    self:SelectConversation(nil)
    if bInit and nil == OldPeerRoleID then
      self:BroadcastSelectedConversation(nil, nil)
    end
    return nil
  end
  local SelectedPeerRoleID = self.SelectedPeerRoleID
  if nil ~= SelectedPeerRoleID then
    for Index, Conversation in ipairs(ConversationList) do
      if nil ~= Conversation and tonumber(Conversation.PeerRoleID) == SelectedPeerRoleID then
        self.SelectedPeerRoleIndex = Index
        if bInit then
          self:BroadcastSelectedConversation(SelectedPeerRoleID, SelectedPeerRoleID)
        end
        return SelectedPeerRoleID
      end
    end
    local FallbackIndex = tonumber(self.SelectedPeerRoleIndex)
    if nil == FallbackIndex or FallbackIndex <= 0 or FallbackIndex > #ConversationList then
      FallbackIndex = #ConversationList
    end
    for Index = FallbackIndex, 1, -1 do
      local Conversation = ConversationList[Index]
      local PeerRoleID = Conversation and tonumber(Conversation.PeerRoleID) or nil
      if nil ~= PeerRoleID and PeerRoleID > 0 then
        self:SelectConversation(PeerRoleID, true, Index)
        return self.SelectedPeerRoleID
      end
    end
    self:SelectConversation(nil)
    return nil
  end
  local First = ConversationList[1]
  local FirstPeerRoleID = First and tonumber(First.PeerRoleID) or nil
  self:SelectConversation(FirstPeerRoleID, true, 1)
  return self.SelectedPeerRoleID
end

function s_CSM_CUI_ChatMainUI:RequestClearChatUnread(PeerRoleID)
  local TargetPeerRoleID = tonumber(PeerRoleID)
  if nil == TargetPeerRoleID or TargetPeerRoleID <= 0 then
    return false
  end
  local Socialization = self.Socialization
  if nil == Socialization or nil == Socialization.Request_ClearChatUnread then
    _SP.Logger.LogWarn("[s_CSM_CUI_ChatMainUI:RequestClearChatUnread] Socialization.Request_ClearChatUnread missing")
    return false
  end
  return Socialization:Request_ClearChatUnread(math.floor(TargetPeerRoleID)) == true
end

function s_CSM_CUI_ChatMainUI:BroadcastSelectedConversation(OldPeerRoleID, NewPeerRoleID)
  if self.OnChatConversationSelected ~= nil then
    self.OnChatConversationSelected:Broadcast(OldPeerRoleID, NewPeerRoleID)
  end
end

function s_CSM_CUI_ChatMainUI:RegisterOnChatConversationSelectedDelegate(LuaObject, Callback, ...)
  return self.OnChatConversationSelected:Register(LuaObject, Callback, ...)
end

function s_CSM_CUI_ChatMainUI:UnRegisterOnChatConversationSelectedDelegate(BindID)
  self.OnChatConversationSelected:UnRegister(BindID)
end

function s_CSM_CUI_ChatMainUI:RegisterOnChatConnectionUnavailableDelegate(LuaObject, Callback, ...)
  return self.OnChatConnectionUnavailable:Register(LuaObject, Callback, ...)
end

function s_CSM_CUI_ChatMainUI:UnRegisterOnChatConnectionUnavailableDelegate(BindID)
  self.OnChatConnectionUnavailable:UnRegister(BindID)
end

function s_CSM_CUI_ChatMainUI:OnInitialize(WaitingList)
  local Socialization = self:GetOtherSubModule("Socialization")
  self.Socialization = Socialization
  if nil == Socialization then
    _SP.Logger.LogError("s_CSM_CUI_ChatMainUI:OnInitialize: Socialization submodule not found")
  else
    self._ConversationListChangedBindID = Socialization:RegisterOnChatConversationListChangedDelegate(self, self.OnReconnectChatConversationListReady)
  end
  self._InitWaitingHandleMap = {}
  self._InitDelegateBindMap = {}
  local ChatSystem = Socialization and Socialization.GetSubModuleSystem and Socialization:GetSubModuleSystem("Chat")
  if nil ~= ChatSystem and not _SP.NetWork:IsNetMode() and not ChatSystem:_Mock_IsRequestEnabled() then
    Socialization:Mock_LoadDefaultChatData()
  end
  for _, Config in ipairs(INIT_DATA_CONFIG) do
    self:RequestInitialChatData(WaitingList, Config)
  end
  self:InitEmojiCache()
end

local function SortBySortIDThenID(A, B)
  local SortA = tonumber(A.SortID) or 0
  local SortB = tonumber(B.SortID) or 0
  if SortA == SortB then
    return (tonumber(A.ID) or 0) < (tonumber(B.ID) or 0)
  end
  return SortA < SortB
end

function s_CSM_CUI_ChatMainUI:InitEmojiCache()
  local PackTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ChatEmojiPackTable) or {}
  local PackList = {}
  for _, Row in pairs(PackTable) do
    if Row and Row.ID ~= nil then
      PackList[#PackList + 1] = Row
    end
  end
  table.sort(PackList, SortBySortIDThenID)
  self.EmojiPackList = PackList
  local EmojiTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ChatEmojiTable) or {}
  local EmojiByPackID = {}
  for _, Row in pairs(EmojiTable) do
    if Row and Row.ID ~= nil and nil ~= Row.PackID then
      local PackID = Row.PackID
      local List = EmojiByPackID[PackID]
      if nil == List then
        List = {}
        EmojiByPackID[PackID] = List
      end
      List[#List + 1] = Row
    end
  end
  for _, List in pairs(EmojiByPackID) do
    table.sort(List, SortBySortIDThenID)
  end
  self.EmojiByPackID = EmojiByPackID
end

function s_CSM_CUI_ChatMainUI:GetEmojiPackList()
  return self.EmojiPackList or {}
end

function s_CSM_CUI_ChatMainUI:GetEmojiListByPackID(PackID)
  if nil == PackID or nil == self.EmojiByPackID then
    return {}
  end
  return self.EmojiByPackID[PackID] or {}
end

function s_CSM_CUI_ChatMainUI:GetEmojiPackByIndex(Index)
  return self.EmojiPackList and self.EmojiPackList[Index] or nil
end

function s_CSM_CUI_ChatMainUI:GetEmojiByPackAndIndex(PackID, Index)
  local List = self:GetEmojiListByPackID(PackID)
  return List[Index]
end

function s_CSM_CUI_ChatMainUI:OnInitializeNetworkData(WaitingList)
end

function s_CSM_CUI_ChatMainUI:RequestReconnectChatDependencies()
  local Socialization = self.Socialization
  if nil == Socialization then
    return
  end
  self:RequestPlayerProfile()
  Socialization:Request_FriendList()
end

function s_CSM_CUI_ChatMainUI:RequestPlayerProfile()
  local Socialization = self.Socialization
  if nil == Socialization then
    return false
  end
  local PlayerUID = Socialization:GetPlayerUID()
  if type(PlayerUID) ~= "number" or PlayerUID <= 0 then
    _SP.Logger.LogWarn("s_CSM_CUI_ChatMainUI:RequestPlayerProfile: Invalid PlayerUID = %s", tostring(PlayerUID))
    return false
  end
  return Socialization:Request_QueryProfile({PlayerUID}, self, self.OnPlayerProfileReady, false) == true
end

function s_CSM_CUI_ChatMainUI:RequestInitialChatData(WaitingList, Config)
  local Socialization = self.Socialization
  if nil == Socialization then
    return
  end
  if Config.Type == "FriendPending" then
    local Handle = WaitingList:RegisterWaitingList(Config.Key)
    if nil ~= Handle then
      self._InitWaitingHandleMap[Config.Key] = Handle
      self._InitDelegateBindMap[Config.Key] = 0
      if nil ~= Socialization.RegisterFriendPendingWaiting then
        Socialization:RegisterFriendPendingWaiting(Config.Key, Handle)
      end
    end
    Socialization[Config.Request](Socialization)
    return
  end
  local Handle = WaitingList:RegisterWaitingList(Config.Key)
  if nil ~= Handle then
    self._InitWaitingHandleMap[Config.Key] = Handle
    if Config.Type ~= "Profile" then
      self._InitDelegateBindMap[Config.Key] = Socialization[Config.Register](Socialization, self, self[Config.Ready])
    else
      self._InitDelegateBindMap[Config.Key] = 0
    end
  end
  if Config.Type == "Profile" then
    if not self:RequestPlayerProfile() then
      self:CompleteInitialWaiting(Config.Key)
    end
  else
    Socialization[Config.Request](Socialization)
  end
end

function s_CSM_CUI_ChatMainUI:CompleteInitialWaiting(Key)
  local Config = INIT_DATA_CONFIG_BY_KEY[Key]
  local BindID = self._InitDelegateBindMap and self._InitDelegateBindMap[Key]
  if nil ~= BindID and nil ~= self.Socialization and nil ~= Config then
    if Config.Type == "Profile" then
      self.Socialization:CancelRequest_QueryProfile(self, self.OnPlayerProfileReady)
    elseif nil ~= Config.UnRegister and 0 ~= BindID then
      self.Socialization[Config.UnRegister](self.Socialization, BindID)
    end
  end
  if self._InitDelegateBindMap ~= nil then
    self._InitDelegateBindMap[Key] = nil
  end
  local Handle = self._InitWaitingHandleMap and self._InitWaitingHandleMap[Key]
  if nil ~= Handle then
    Handle:OnWaitingOver()
    self._InitWaitingHandleMap[Key] = nil
  end
end

function s_CSM_CUI_ChatMainUI:ClearInitialWaiting()
  if self._InitDelegateBindMap ~= nil then
    for Key in pairs(self._InitDelegateBindMap) do
      self:CompleteInitialWaiting(Key)
    end
  end
  self._InitWaitingHandleMap = nil
  self._InitDelegateBindMap = nil
end

function s_CSM_CUI_ChatMainUI:OnPlayerProfileReady(Result, QueryResultList)
  if self._InitWaitingHandleMap == nil or nil == self._InitWaitingHandleMap.Chat_PlayerProfile then
    return
  end
  if 0 ~= Result then
    _SP.Logger.LogWarn("s_CSM_CUI_ChatMainUI:OnPlayerProfileReady: Query failed, Result = %s", tostring(Result))
  end
  self:CompleteInitialWaiting("Chat_PlayerProfile")
end

function s_CSM_CUI_ChatMainUI:OnChatConversationListReady()
  self:CompleteInitialWaiting("Chat_ChatConversationList")
end

function s_CSM_CUI_ChatMainUI:OnDisConnected()
  if not self.IsDisConnected then
    self._ReconnectSelectedPeerRoleID = self.SelectedPeerRoleID
  end
  self.IsDisConnected = true
  self.bReconnectConversationListPending = true
  self:ClearInitialWaiting()
  self.OnChatConnectionUnavailable:Broadcast()
end

function s_CSM_CUI_ChatMainUI:OnEstablished()
  if not self.IsDisConnected then
    return
  end
  _SP.Logger.Log("s_CSM_CUI_ChatMainUI: OnEstablished")
  self.IsDisConnected = false
  self:RequestReconnectChatDependencies()
end

function s_CSM_CUI_ChatMainUI:OnReconnectChatConversationListReady()
  if not self.bReconnectConversationListPending or self.IsDisConnected then
    return
  end
  self.bReconnectConversationListPending = false
  local PeerRoleID = self._ReconnectSelectedPeerRoleID
  self._ReconnectSelectedPeerRoleID = nil
  if nil == PeerRoleID or self.SelectedPeerRoleID ~= PeerRoleID or nil == self.Socialization then
    return
  end
  if nil == self.Socialization:GetChatConversationData(PeerRoleID) then
    return
  end
  self.Socialization:Request_InitialChatMessageList(PeerRoleID)
end

function s_CSM_CUI_ChatMainUI:OnActive()
end

function s_CSM_CUI_ChatMainUI:SetRestoreSelectedPeerRoleID(PeerRoleID)
  local NewPeerRoleID = tonumber(PeerRoleID)
  if nil == NewPeerRoleID or NewPeerRoleID <= 0 then
    _SP.Logger.LogWarn("[s_CSM_CUI_ChatMainUI:SetRestoreSelectedPeerRoleID] invalid PeerRoleID=%s", tostring(PeerRoleID))
    return
  end
  if nil == self.HandleProxy or nil == self.HandleProxy.SetSwitcherParams then
    _SP.Logger.LogWarn("[s_CSM_CUI_ChatMainUI:SetRestoreSelectedPeerRoleID] HandleProxy.SetSwitcherParams missing")
    return
  end
  self.HandleProxy:SetSwitcherParams(_SP.SystemFunctionController.Config.SystemFunctionType.ChatUI, {
    SelectedPeerRoleID = math.floor(NewPeerRoleID)
  })
end

function s_CSM_CUI_ChatMainUI:OnSystemFunctionActive(Params, SystemFunctionType)
  local ActiveParams = Params and Params.ActiveParams
  local ChatUIParams = ActiveParams and ActiveParams.ChatUI
  local SwitcherParams = Params and Params.SwitcherParams
  local PeerRoleID = SwitcherParams and SwitcherParams.SelectedPeerRoleID
  local PeerRoleIndex = SwitcherParams and SwitcherParams.SelectedPeerRoleIndex
  if nil == PeerRoleID and nil ~= ChatUIParams then
    PeerRoleID = ChatUIParams.SelectedPeerRoleID
    PeerRoleIndex = ChatUIParams.SelectedPeerRoleIndex
  end
  if nil ~= PeerRoleID then
    self:SelectConversation(PeerRoleID, false, PeerRoleIndex)
  end
  self.ParentSubModule:OpenWidget(WIDGET_NAME)
end

function s_CSM_CUI_ChatMainUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  if self.HandleProxy ~= nil and self.HandleProxy:IsSwitcherParamsValuable() then
    self.HandleProxy:SetSwitcherParams(_SP.SystemFunctionController.Config.SystemFunctionType.ChatUI, {
      SelectedPeerRoleID = self.SelectedPeerRoleID,
      SelectedPeerRoleIndex = self.SelectedPeerRoleIndex
    })
  end
  self:SelectConversation(nil, false)
  self._ReconnectSelectedPeerRoleID = nil
  self.SelectedPeerRoleID = nil
  self.SelectedPeerRoleIndex = nil
  self.ParentSubModule:CloseWidget(WIDGET_NAME)
end

function s_CSM_CUI_ChatMainUI:TryExitSystem()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
  end
end

function s_CSM_CUI_ChatMainUI:OnClear(WaitingList)
end

function s_CSM_CUI_ChatMainUI:OnUnInitialize()
  if self._ConversationListChangedBindID ~= nil then
    if nil ~= self.Socialization then
      self.Socialization:UnRegisterOnChatConversationListChangedDelegate(self._ConversationListChangedBindID)
    end
    self._ConversationListChangedBindID = nil
  end
  if nil ~= self.NetHandler_NetDisConnected then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetDisConnected)
    self.NetHandler_NetDisConnected = nil
  end
  if nil ~= self.NetHandler_NetReconnecting then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetReconnecting)
    self.NetHandler_NetReconnecting = nil
  end
  if nil ~= self.NetHandler_NetEstablished then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetEstablished)
    self.NetHandler_NetEstablished = nil
  end
  if nil ~= self.OnChatConversationSelected then
    self.OnChatConversationSelected:RemoveAll()
    self.OnChatConversationSelected = nil
  end
  if nil ~= self.OnChatConnectionUnavailable then
    self.OnChatConnectionUnavailable:RemoveAll()
    self.OnChatConnectionUnavailable = nil
  end
  self:ClearInitialWaiting()
  self.SelectedPeerRoleID = nil
  self.SelectedPeerRoleIndex = nil
  self.EmojiPackList = nil
  self.EmojiByPackID = nil
  self.IsDisConnected = false
  self.bReconnectConversationListPending = false
  self._ReconnectSelectedPeerRoleID = nil
  self.Socialization = nil
  self.HandleProxy = nil
end

return s_CSM_CUI_ChatMainUI
