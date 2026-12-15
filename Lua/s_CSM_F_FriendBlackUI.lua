local s_CSM_F_FriendBlackUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local WIDGET_NAME = "UMG_Friend_Blacklist"
local BLACKLIST_TYPE_FRIEND = 1
local BLACKLIST_TYPE_PS = 2

local function ResolveBlacklistType(Params)
  local TypeParams
  if type(Params) == "table" then
    local LoadParams = Params.LoadParams
    if type(LoadParams) == "table" then
      TypeParams = LoadParams.FriendBlackUI or LoadParams
    end
    if type(TypeParams) ~= "table" then
      local ActiveParams = Params.ActiveParams
      if type(ActiveParams) == "table" then
        TypeParams = ActiveParams.FriendBlackUI or ActiveParams
      end
    end
    if type(TypeParams) ~= "table" then
      TypeParams = Params.SwitcherParams
    end
  end
  if type(TypeParams) ~= "table" then
    return BLACKLIST_TYPE_FRIEND
  end
  local BlacklistType = tonumber(TypeParams[1])
  if BlacklistType == BLACKLIST_TYPE_PS then
    return BLACKLIST_TYPE_PS
  end
  return BLACKLIST_TYPE_FRIEND
end

function s_CSM_F_FriendBlackUI:OnConstruct(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.FriendBlackUI,
    WidgetName = WIDGET_NAME
  })
end

function s_CSM_F_FriendBlackUI:OnInitialize(waitingList)
  local Socialization = self:GetOtherSubModule("Socialization")
  self._Socialization = Socialization
  if nil == Socialization then
    _SP.Logger.LogError("s_CSM_F_FriendBlackUI:OnInitialize: Socialization submodule not found")
  end
end

function s_CSM_F_FriendBlackUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_F_FriendBlackUI:OnSystemFunctionActive(Params, SystemFunctionType)
  local BlacklistType = ResolveBlacklistType(Params)
  local bIsPSBlacklist = BlacklistType == BLACKLIST_TYPE_PS
  local ViewModel = self.ParentSubModule and self.ParentSubModule:GetViewModel()
  local Controller = ViewModel and ViewModel:GetWidgetLuaObject(WIDGET_NAME)
  if Controller and Controller.SetIsPSBlacklist then
    Controller:SetIsPSBlacklist(bIsPSBlacklist)
  end
  self.ParentSubModule:OpenWidget(WIDGET_NAME)
end

function s_CSM_F_FriendBlackUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  self.ParentSubModule:CloseWidget(WIDGET_NAME)
end

function s_CSM_F_FriendBlackUI:OnSystemFunctionLoad(Params, WaitingList, SystemFunctionType)
  local Socialization = self._Socialization
  if nil == Socialization then
    return
  end
  local BlacklistType = ResolveBlacklistType(Params)
  if BlacklistType == BLACKLIST_TYPE_PS then
    Socialization:Request_PSBlacklist(true)
    return
  end
  local Handle = WaitingList:RegisterWaitingList("Friend_Blacklist")
  if nil ~= Handle and nil ~= Socialization.RegisterFriendPendingWaiting then
    Socialization:RegisterFriendPendingWaiting("Friend_Blacklist", Handle)
  end
  Socialization:Request_Blacklist()
end

function s_CSM_F_FriendBlackUI:OnActive()
end

function s_CSM_F_FriendBlackUI:TryExitSystem()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
  end
end

function s_CSM_F_FriendBlackUI:OnClear(waitingList)
end

function s_CSM_F_FriendBlackUI:OnUnInitialize()
  self._Socialization = nil
  self.HandleProxy = nil
end

return s_CSM_F_FriendBlackUI
