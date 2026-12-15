local MainModule_LoginV1 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_LoginV1.MainModuleConfig = _SP.MakeClass("Module/MainModule_LoginV1/MainModuleConfig_LoginV1"):New()
MainModule_LoginV1.SubModuleListConfig = _SP.MakeClass("Module/MainModule_LoginV1/SubModuleList_LoginV1"):New()
local WorldPakLoadingProgressCap = 23
local WorldPakLoadingFallbackSeconds = 6
local EmptyLoadingInfo = {}

function MainModule_LoginV1:OnConstruct()
  self.loginBindId = _SP.NetWork:RegisterLoginDoneDelegate(self, self.OnLoginDone)
  self.loginBindId_CreateRole = _SP.NetWork:RegisterCreateRoleDoneDelegate(self, self.OnCreateRoleRet)
  self.InputId = _SP.LocalCacheManager:GetLCCommonSetting(1, _SP.LocalCacheManager.SystemType.Login, "InputId") or "a"
  self.InputPassword = _SP.LocalCacheManager:GetLCCommonSetting(1, _SP.LocalCacheManager.SystemType.Login, "password") or "a"
  self.loginBindId_LoginRole = _SP.NetWork:RegisterNetHandler(_SP.NetWork.LoginType.RoleLoginDone, self, self.OnLoginRoleRet)
end

function MainModule_LoginV1:OnInitialize()
  self.bStartupMediaReleased = false
  _SP.VersionUpdateManager.Resource:StartPlayLoginLoopVid()
  _SP.SPUtil.ShowMouseCursor(true, "MainModule_LoginV1")
  _SP.WorldStateSystem:OnUISystemStart()
  _SP.VersionUpdateManager:ResetWorldPakMountState()
  self.bWorldPakMountBlockedHandled = false
  self.PendingRolePakBindID = _SP.VersionUpdateManager:RegisterOnAllPakMounted(self, self.OnAllPakMounted_RoleLogin)
  self.PendingRolePakBlockedBindID = _SP.VersionUpdateManager:RegisterOnPakMountBlocked(self, self.OnPakMountBlocked_RoleLogin)
end

function MainModule_LoginV1:OnUnInitialize()
  if self.loginBindId then
    _SP.NetWork:UnRegisterLoginDoneDelegate(self.loginBindId)
  end
  self.loginBindId = nil
  if self.loginBindId_CreateRole then
    _SP.NetWork:UnegisterCreateRoleDoneDelegate()
  end
  self.loginBindId_CreateRole = nil
  if self.loginBindId_LoginRole then
    _SP.NetWork:UnRegisterNetHandler(self.loginBindId_LoginRole)
  end
  self.loginBindId_LoginRole = nil
  if self.PendingRolePakBindID then
    _SP.VersionUpdateManager:UnregisterOnAllPakMounted(self.PendingRolePakBindID)
    self.PendingRolePakBindID = nil
  end
  if self.PendingRolePakBlockedBindID then
    _SP.VersionUpdateManager:UnregisterOnPakMountBlocked(self.PendingRolePakBlockedBindID)
    self.PendingRolePakBlockedBindID = nil
  end
  self:HideWorldPakLoadingCover()
  self.PendingRoleLoginMsg = nil
  self.bWorldPakMountBlockedHandled = nil
  _SP.SPUtil.ShowMouseCursor(false, "MainModule_LoginV1")
  if nil ~= _SP.WorldStateSystem then
    _SP.WorldStateSystem:OnUISystemEnd()
  end
end

function MainModule_LoginV1:IsMainModuleInitializeBySelf()
  return true
end

function MainModule_LoginV1:BeginLeaveLoginForWorld()
  if self.bStartupMediaReleased then
    return
  end
  self.bStartupMediaReleased = true
  _SP.VersionUpdateManager.Resource:ReleaseAllMediaHandles()
end

function MainModule_LoginV1:OnLoginDone(errorcode, playerInfo)
  if 0 ~= errorcode then
    local SystemV1 = self.SubModules.LoginV1.SubSystems.SystemV1
    if SystemV1.bBanHandled then
      SystemV1.bBanHandled = nil
      return
    end
    local rawErrorCode = errorcode
    if 28 == errorcode then
      errorcode = 1806
    end
    if 16 == errorcode then
      errorcode = 1807
    end
    if 5 == errorcode then
      errorcode = 1808
    end
    local args = {}
    args.title = _SP.MultiLanguageManager:GetLanguageTransData(1040)
    if rawErrorCode == _SP.MsgEnum.EnmTextCode.ENM_TEXT_NOT_IN_WHITE_LIST then
      args.title = _SP.MultiLanguageManager:GetLanguageTransData(1010000050)
      args.content = _SP.MultiLanguageManager:GetLanguageTransData(1010010005)
    else
      local errorTip = _SP.MultiLanguageManager:GetLanguageTransData(errorcode) or "errorcode not find : " .. errorcode
      args.content = _SP.UIUtil.AppendErrorCode(errorTip, rawErrorCode)
    end
    args.ConfirmDescId = 1010300233
    if rawErrorCode == _SP.MsgEnum.EnmTextCode.ENM_TEXT_CS_PB_VERDIFF or rawErrorCode == _SP.MsgEnum.EnmTextCode.ENM_TEXT_ACC_LOGIN_VERSION_NOT_MATCH or rawErrorCode == _SP.MsgEnum.EnmTextCode.ENM_TEXT_ACC_LOGIN_BAD_CLIENT_VERSION then
      args.ConfirmDescId = 1010000048
      args.isNotShowClose = true
      args.luaObject = _SP.VersionUpdateManager
      args.confirmCallBack = _SP.VersionUpdateManager.JumpToVersionUpdate
    end
    _SP.UIManager:ShowCommonDialogWidget_Hover(args)
    return
  end
  local vm = self.SubModules.LoginV1:GetViewModel()
  _SP.LocalCacheManager:SaveCommonSetting(1, _SP.LocalCacheManager.SystemType.Login, "InputId", vm.InputID)
  _SP.LocalCacheManager:SaveCommonSetting(1, _SP.LocalCacheManager.SystemType.Login, "password", vm.InputPassword)
  local loginSystem = self.SubModules.LoginV1.SubSystems.SystemV1
  loginSystem.ServerSelectionFlow:SaveLastLoginServerInfo(loginSystem:GetSelectServerInfo())
  local QueueSystem = self.SubModules.LoginV1.SubSystems.QueueSystem
  QueueSystem:OnAccountLoginReceived(playerInfo)
end

function MainModule_LoginV1:OnCreateRoleRet(errorcode, playerInfo)
  if 0 ~= errorcode then
    local args = {}
    args.title = "error"
    local errorTip = _SP.MultiLanguageManager:GetLanguageTransData(errorcode) or "errorcode not find : " .. errorcode
    args.content = _SP.UIUtil.AppendErrorCode(errorTip, errorcode)
    self.SubModules.Popup.SubSystems.PopupSystem:OnOpenDialog(args)
    return
  end
  if nil ~= playerInfo then
    _SP.NetWork:LoginRole(playerInfo.role_id)
  else
    _SP.Logger.LogWarn("[LoginProcedure] MainModule_LoginV1:OnCreateRoleRet: playerInfo is nil !!!")
  end
end

function MainModule_LoginV1:OnLoginRoleRet(msg)
  if _SP.VersionUpdateManager:IsWorldPakMountBlocked() then
    self:OnPakMountBlocked_RoleLogin(_SP.VersionUpdateManager:GetWorldPakMountBlockReason())
    return
  end
  _SP.Logger.Log("[LoginProcedure] MainModule_LoginV1:OnLoginRoleRet Login flow finished successfully, start loading scene")
  if not _SP.VersionUpdateManager:IsWorldPakMountDone() then
    _SP.Logger.Log("[LoginProcedure] MainModule_LoginV1:OnLoginRoleRet world paks still mounting, defer until OnAllPakMounted")
    self.PendingRoleLoginMsg = msg
    self:ShowWorldPakLoadingCover(msg)
    return
  end
  self:DoOnLoginRoleRet(msg)
end

function MainModule_LoginV1:OnAllPakMounted_RoleLogin()
  _SP.Logger.Log("[LoginProcedure] MainModule_LoginV1:OnAllPakMounted_RoleLogin world paks ready, resuming login")
  local msg = self.PendingRoleLoginMsg
  self.PendingRoleLoginMsg = nil
  if nil ~= msg then
    self:DoOnLoginRoleRet(msg)
  end
end

function MainModule_LoginV1:OnPakMountBlocked_RoleLogin(Reason)
  self.PendingRoleLoginMsg = nil
  self:HideWorldPakLoadingCover()
  _SP.NetWork.roleLoginDoneMsg = nil
  _SP.NetWork.loginState = _SP.NetWork.LoginType.NotLogin
  if self.bWorldPakMountBlockedHandled then
    return
  end
  self.bWorldPakMountBlockedHandled = true
  _SP.Logger.LogError("[LoginProcedure] MainModule_LoginV1:OnPakMountBlocked_RoleLogin reason=" .. tostring(Reason))
  if nil ~= _SP.NetWork.PlayerInfo and nil ~= _SP.NetWork.PlayerInfo.role_id then
    _SP.NetWork:LogOutRole(false)
  end
  local LoginV1 = self.SubModules.LoginV1
  LoginV1.SubSystems.SystemV1:AbortLogin(Reason)
  LoginV1.SubSystems.QueueSystem:TerminateConnectionAndReset()
  _SP.NetWork:ForceLogOutUIByID(1010000083, 1010000118)
end

function MainModule_LoginV1:DoOnLoginRoleRet(msg)
  local System = self.SubModules.LoginV1:GetSubModuleSystem("SystemV1")
  if nil ~= System then
    if System.bWithConnect == true then
      System:ShowConnectSuccessToast()
      self:HandoffWorldPakLoadingCover()
      System:OnMapIDCallback(msg)
    else
      self:HideWorldPakLoadingCover()
      self.SubModules.LoginV1:OpenWidget("UMG_Login_LevelSelect")
    end
  else
    self:HideWorldPakLoadingCover()
    _SP.Logger.LogWarn("[LoginProcedure] MainModule_LoginV1:OnLoginRoleRet: LoginV1.SystemV1 not found !")
  end
end

function MainModule_LoginV1:ShowWorldPakLoadingCover(msg)
  if self.WorldPakAbortBindID == nil then
    self.WorldPakAbortBindID = self.SubModules.LoginV1.SubSystems.SystemV1:RegisterDelAbortLogin(self, self.OnWorldPakLoadingInterrupted)
  end
  if nil == self.WorldPakResetBindID then
    self.WorldPakResetBindID = self.SubModules.LoginV1.SubSystems.FlowAbortSystem:RegisterResetHandler(self, self.OnWorldPakLoadingInterrupted)
  end
  if self.WorldPakLoadingCoverShown == true then
    return
  end
  if 0 ~= msg.result then
    return
  end
  if nil == _SP.UIManager.CommonLoadingWidget then
    return
  end
  self.WorldPakLoadingCoverShown = true
  self.WorldPakLoadingProgress = 0
  self.WorldPakLoadingElapsed = 0
  local mapID = msg.map_id
  _SP.Logger.Log("[LoginProcedure] MainModule_LoginV1:ShowWorldPakLoadingCover map_id=" .. tostring(mapID))
  _SP.UIManager:ShowLoadingWidget(_SP.ModuleManager.CurrentModuleType, _SP.ModuleManager.CurrentModuleType, _SP.CommonDefine.CommonLoadingType.SwitchModule, mapID)
  self.WorldPakLoadingTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnWorldPakLoadingTick)
end

function MainModule_LoginV1:OnWorldPakLoadingInterrupted()
  self.PendingRoleLoginMsg = nil
  _SP.NetWork.roleLoginDoneMsg = nil
  _SP.NetWork.loginState = _SP.NetWork.LoginType.NotLogin
  self:HideWorldPakLoadingCover()
end

function MainModule_LoginV1:OnWorldPakLoadingTick(DeltaTime)
  self.WorldPakLoadingElapsed = self.WorldPakLoadingElapsed + DeltaTime
  local pakMountExt = UE.UPakMountExt.Get()
  local total = pakMountExt:GetMountPakTotalCount()
  local mounted = pakMountExt:GetMountPakMountedCount()
  local percent
  if total > 0 and total > mounted then
    percent = mounted / total * WorldPakLoadingProgressCap
  else
    percent = WorldPakLoadingProgressCap * (1 - math.exp(-self.WorldPakLoadingElapsed / WorldPakLoadingFallbackSeconds))
  end
  self.WorldPakLoadingProgress = math.max(percent, self.WorldPakLoadingProgress)
  _SP.UIManager.CommonLoadingWidget:RefreshLoading(EmptyLoadingInfo, math.floor(self.WorldPakLoadingProgress), DeltaTime)
end

function MainModule_LoginV1:StopWorldPakLoadingTick()
  if self.WorldPakLoadingTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.WorldPakLoadingTickHandle)
    self.WorldPakLoadingTickHandle = nil
  end
  self.WorldPakLoadingElapsed = nil
  self.WorldPakLoadingProgress = nil
end

function MainModule_LoginV1:HideWorldPakLoadingCover()
  self:StopWorldPakLoadingTick()
  self:UnregisterWorldPakLoadingAbort()
  local bHasPendingHandoff = _SP.UIManager ~= nil and nil ~= _SP.UIManager.NextLoadingStartPercent
  if self.WorldPakLoadingCoverShown ~= true and not bHasPendingHandoff then
    return
  end
  self.WorldPakLoadingCoverShown = nil
  if _SP.UIManager ~= nil then
    _SP.UIManager:HideLoadingWidget()
  end
end

function MainModule_LoginV1:HandoffWorldPakLoadingCover()
  self:StopWorldPakLoadingTick()
  if self.WorldPakLoadingCoverShown ~= true then
    return
  end
  _SP.UIManager.CommonLoadingWidget:RefreshLoading(EmptyLoadingInfo, WorldPakLoadingProgressCap, 0)
  _SP.UIManager.NextLoadingStartPercent = WorldPakLoadingProgressCap
  self.WorldPakLoadingCoverShown = nil
end

function MainModule_LoginV1:UnregisterWorldPakLoadingAbort()
  if self.WorldPakAbortBindID ~= nil then
    self.SubModules.LoginV1.SubSystems.SystemV1:UnregisterDelAbortLogin(self.WorldPakAbortBindID)
    self.WorldPakAbortBindID = nil
  end
  if nil ~= self.WorldPakResetBindID then
    self.SubModules.LoginV1.SubSystems.FlowAbortSystem:UnregisterResetHandler(self.WorldPakResetBindID)
    self.WorldPakResetBindID = nil
  end
end

return MainModule_LoginV1
