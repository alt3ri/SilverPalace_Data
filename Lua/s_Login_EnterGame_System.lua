local s_Login_EnterGame_System = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local EnterGameDefines = require("Module/MainModule_LoginV1/SM_LoginV1_LoginV1/ModuleSystem/EnterGame/EnterGameDefines")
local EnterGameStepChain = require("Module/MainModule_LoginV1/SM_LoginV1_LoginV1/ModuleSystem/EnterGame/EnterGameStepChain")
local EnterGameStep_VersionCheck = require("Module/MainModule_LoginV1/SM_LoginV1_LoginV1/ModuleSystem/EnterGame/EnterGameStep_VersionCheck")
local EnterGameStep_PakKey = require("Module/MainModule_LoginV1/SM_LoginV1_LoginV1/ModuleSystem/EnterGame/EnterGameStep_PakKey")
local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")

function s_Login_EnterGame_System:OnConstruct(WaitingList)
  self.PakKeyNtfID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_PAK_KEY_NTF.cmd, self, self.OnPakKeyNtf)
  self.DisConnectedID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnDisConnected)
  self.ReconnectingID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.Reconnecting, self, self.OnReconnecting)
  self.OnEstablishID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnReestablished)
  self.ReconnectAckID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.ReconnectAck, self, self.OnReconnectAck)
  self.pendingPlayerInfo = nil
  self.bAccountLoginReceived = false
  self:BuildSteps()
end

function s_Login_EnterGame_System:OnInitialize(WaitingList)
  _SP.Logger.Log("[LoginProcedure] s_Login_EnterGame_System:OnInitialize")
  self.DelEnterGameReady = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.VersionCheckedID = _SP.VersionUpdateManager.VersionQuery:RegisterDelVersionChecked(self, self.OnVersionChecked)
  self.ResetHandlerID = self:GetFlowAbortSystem():RegisterResetHandler(self, self.Reset)
end

function s_Login_EnterGame_System:OnUnInitialize()
  if self.PakKeyNtfID ~= nil then
    _SP.NetWork:UnRegisterNetHandler(self.PakKeyNtfID)
    self.PakKeyNtfID = nil
  end
  if nil ~= self.DisConnectedID then
    _SP.NetWork:UnRegisterNetHandler(self.DisConnectedID)
    self.DisConnectedID = nil
  end
  if nil ~= self.ReconnectingID then
    _SP.NetWork:UnRegisterNetHandler(self.ReconnectingID)
    self.ReconnectingID = nil
  end
  if nil ~= self.OnEstablishID then
    _SP.NetWork:UnRegisterNetHandler(self.OnEstablishID)
    self.OnEstablishID = nil
  end
  if nil ~= self.ReconnectAckID then
    _SP.NetWork:UnRegisterNetHandler(self.ReconnectAckID)
    self.ReconnectAckID = nil
  end
  if nil ~= self.VersionCheckedID then
    _SP.VersionUpdateManager.VersionQuery:UnregisterDelVersionChecked(self.VersionCheckedID)
    self.VersionCheckedID = nil
  end
  if nil ~= self.ResetHandlerID then
    self:GetFlowAbortSystem():UnregisterResetHandler(self.ResetHandlerID)
    self.ResetHandlerID = nil
  end
  self.stepChain:Cancel()
end

function s_Login_EnterGame_System:OnCoreTick(DeltaTime)
  self.stepChain:Tick(DeltaTime)
end

function s_Login_EnterGame_System:BuildSteps()
  self.steps = {
    [EnterGameDefines.StepName.VersionCheck] = EnterGameStep_VersionCheck.New(),
    [EnterGameDefines.StepName.PakKey] = EnterGameStep_PakKey.New()
  }
  local orderedSteps = {}
  for _, stepName in ipairs(EnterGameDefines.StepOrder) do
    local step = self.steps[stepName]
    if nil == step then
      _SP.Logger.LogError("[LoginProcedure] s_Login_EnterGame_System:BuildSteps unknown step " .. tostring(stepName))
    else
      orderedSteps[#orderedSteps + 1] = step
    end
  end
  self.stepChain = EnterGameStepChain.New({
    steps = orderedSteps,
    owner = self,
    onAllPassed = self.OnStepsAllPassed,
    onFailed = self.OnStepsFailed,
    onBeforeStep = self.OnBeforeStep
  })
end

function s_Login_EnterGame_System:OnBeforeStep(stepName)
  if stepName ~= EnterGameDefines.StepName.PakKey then
    return true
  end
  if _SP.VersionUpdateManager.Authentic:CanEnterGame() then
    return true
  end
  _SP.Logger.Log("[LoginProcedure] s_Login_EnterGame_System:OnBeforeStep blocked by anti-addiction, skip role flow")
  self.pendingPlayerInfo = nil
  self.bAccountLoginReceived = false
  self.DelEnterGameReady:Broadcast()
  return false
end

function s_Login_EnterGame_System:OnStepsAllPassed()
  if not self.bAccountLoginReceived then
    _SP.Logger.LogError("[LoginProcedure] s_Login_EnterGame_System:OnStepsAllPassed bAccountLoginReceived=false! state machine corrupted - role flow not dispatched")
    return
  end
  _SP.Logger.Log("[LoginProcedure] s_Login_EnterGame_System:OnStepsAllPassed dispatching role flow")
  self:DispatchRoleFlow()
  self.DelEnterGameReady:Broadcast()
end

function s_Login_EnterGame_System:OnStepsFailed(textId)
  _SP.Logger.LogError("[LoginProcedure] s_Login_EnterGame_System:OnStepsFailed textId=" .. tostring(textId))
  self:GetFlowAbortSystem():Terminate(textId)
end

function s_Login_EnterGame_System:DispatchRoleFlow()
  local hasRole = self.pendingPlayerInfo ~= nil and nil ~= self.pendingPlayerInfo.role_id
  if hasRole then
    _SP.NetWork:LoginRole(self.pendingPlayerInfo.role_id)
  else
    _SP.Logger.LogFormat("[LoginProcedure] s_Login_EnterGame_System:DispatchRoleFlow playerInfo=nil, dispatching CreateRole")
    _SP.NetWork:CreateRole()
  end
  self.pendingPlayerInfo = nil
  self.bAccountLoginReceived = false
end

function s_Login_EnterGame_System:OnAccountLoginReceived(playerInfo)
  _SP.Logger.Log("[LoginProcedure] s_Login_EnterGame_System:OnAccountLoginReceived role_id=" .. tostring(playerInfo and playerInfo.role_id or "nil"))
  self.pendingPlayerInfo = playerInfo
  self.bAccountLoginReceived = true
  self.stepChain:Run()
end

function s_Login_EnterGame_System:RegisterDelEnterGameReady(luaObj, callback, ...)
  return self.DelEnterGameReady:Register(luaObj, callback, ...)
end

function s_Login_EnterGame_System:UnregisterDelEnterGameReady(bindId)
  self.DelEnterGameReady:UnRegister(bindId)
end

function s_Login_EnterGame_System:Reset(reason)
  _SP.Logger.Log("[LoginProcedure] s_Login_EnterGame_System:Reset reason=" .. tostring(reason))
  self.pendingPlayerInfo = nil
  self.bAccountLoginReceived = false
  self.stepChain:Cancel()
end

function s_Login_EnterGame_System:OnVersionChecked(bPassed, textId)
  self.steps[EnterGameDefines.StepName.VersionCheck]:OnVersionChecked(bPassed, textId)
end

function s_Login_EnterGame_System:OnPakKeyNtf(msgInfo)
  self.steps[EnterGameDefines.StepName.PakKey]:OnNtf(msgInfo)
end

function s_Login_EnterGame_System:OnDisConnected(info)
  if not self.stepChain:IsRunning() then
    return
  end
  _SP.Logger.LogWarn("[LoginProcedure] s_Login_EnterGame_System:OnDisConnected during enter-game steps")
  self:GetFlowAbortSystem():Terminate(EnterGameDefines.TextId.Disconnected)
end

function s_Login_EnterGame_System:OnReconnecting(info)
  if not self.stepChain:IsRunning() then
    return
  end
  _SP.Logger.LogWarn("[LoginProcedure] s_Login_EnterGame_System:OnReconnecting during enter-game steps")
  self.stepChain:OnReconnecting()
end

function s_Login_EnterGame_System:OnReestablished(info)
  if not self.stepChain:IsRunning() then
    return
  end
  _SP.Logger.Log("[LoginProcedure] s_Login_EnterGame_System:OnReestablished reconnect succeeded")
  self.stepChain:OnReestablished()
end

function s_Login_EnterGame_System:OnReconnectAck(info)
  if not self.stepChain:IsRunning() then
    return
  end
  _SP.Logger.LogWarn("[LoginProcedure] s_Login_EnterGame_System:OnReconnectAck reconnect exhausted")
  self:GetFlowAbortSystem():Terminate(EnterGameDefines.TextId.Disconnected)
end

function s_Login_EnterGame_System:GetFlowAbortSystem()
  return self:GetSubModuleOtherSystem("FlowAbortSystem")
end

return s_Login_EnterGame_System
