local s_CSM_P_ReconnectTips = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_P_ReconnectTips:OnConstruct(waitingList)
  self.NeedReconnectLogin = false
  self.IsReconnecting = false
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetReconnecting = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.Reconnecting, self, self.OnOpenTryReconnectUI)
  self.NetOnEstablish = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablishedEvent)
  self.NetReconnectAck = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.ReconnectAck, self, self.SetOpenConfirmReconnectUI)
end

function s_CSM_P_ReconnectTips:OnInitialize(waitingList)
end

function s_CSM_P_ReconnectTips:OnInitializeNetworkData(waitingList)
end

function s_CSM_P_ReconnectTips:OnActive()
end

function s_CSM_P_ReconnectTips:OnCoreTick(DeltaTime)
  if self.ReconnectUIDisappearTimer ~= nil then
    self.ReconnectUIDisappearTimer:TickEvent(DeltaTime)
  end
end

function s_CSM_P_ReconnectTips:OnClear(waitingList)
end

function s_CSM_P_ReconnectTips:OnUnInitialize()
  if self.NetReconnecting then
    _SP.NetWork:UnRegisterNetHandler(self.NetReconnecting)
    self.NetReconnecting = nil
  end
  if self.NetOnEstablish then
    _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablish)
    self.NetOnEstablish = nil
  end
  if self.NetReconnectAck then
    _SP.NetWork:UnRegisterNetHandler(self.NetReconnectAck)
    self.NetReconnectAck = nil
  end
  if nil ~= self.ReconnectUIDisappearTimer then
    self.ReconnectUIDisappearTimer:UnBind()
    self.ReconnectUIDisappearTimer:Reset()
    self.ReconnectUIDisappearTimer = nil
  end
end

function s_CSM_P_ReconnectTips:OnOpenTryReconnectUI(info)
  _SP.Logger.Log("s_CSM_P_ReconnectTips:OnOpenTryReconnectUI")
  if _SP.VersionUpdateManager:IsInLoginProcedure() then
    _SP.Logger.Log("s_CSM_P_ReconnectTips:OnOpenTryReconnectUI in login procedure, return")
    return
  end
  if not self.IsReconnecting then
    self.NetworkErrorInfo = info
    self.IsReconnecting = true
    local ViewModelHere = self.ParentSubModule:GetViewModel()
    ViewModelHere:OpenWidget("UMG_Popup_ReconnectUI")
    local TimeDilation = self:GetOtherSubModule("TimeDilation")
    if TimeDilation then
      TimeDilation:RequestGamePause(_SP.CommonDefine.PauseGameReason.Reconnecting)
    end
    local RoleManager = self:GetOtherSubModule("RoleManager")
    if RoleManager then
      RoleManager:DisableAllInputAction(true)
    end
  end
end

function s_CSM_P_ReconnectTips:OnEstablishedEvent()
  if self.IsReconnecting then
    self:OnDisappearTryReconnectUI()
    self.IsReconnecting = false
    local TimeDilation = self:GetOtherSubModule("TimeDilation")
    if TimeDilation then
      TimeDilation:CancelGamePause(_SP.CommonDefine.PauseGameReason.Reconnecting)
    end
    local RoleManager = self:GetOtherSubModule("RoleManager")
    if RoleManager then
      RoleManager:DisableAllInputAction(false)
    end
  end
end

function s_CSM_P_ReconnectTips:OnDisappearTryReconnectUI()
  local ViewModelHere = self.ParentSubModule:GetViewModel()
  local WidgetObj = ViewModelHere:GetWidgetBlueprintObject("UMG_Popup_ReconnectUI")
  if nil == WidgetObj or not WidgetObj:IsValid() then
    _SP.Logger.LogWarn("s_CSM_P_ReconnectTips:OnDisappearTryReconnectUI UMG_Popup_ReconnectUI is not valid")
    return
  end
  local OutAnimation = WidgetObj.Out
  if nil == OutAnimation or not OutAnimation:IsValid() then
    _SP.Logger.LogWarn("s_CSM_P_ReconnectTips:OnDisappearTryReconnectUI Out animation is not valid, close without animation")
    self:OnCloseTryReconnectUI()
    return
  end
  self.ReconnectUIDisappearTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.ReconnectUIDisappearTimer:Bind(self, self.OnCloseTryReconnectUI)
  WidgetObj:PlayAnimation(OutAnimation, 0, 1)
  self.ReconnectUIDisappearTimer:Start(false, WidgetObj.Ani_Out_Time)
end

function s_CSM_P_ReconnectTips:OnCloseTryReconnectUI()
  local ViewModelHere = self.ParentSubModule:GetViewModel()
  ViewModelHere:CloseWidget("UMG_Popup_ReconnectUI")
  if self.ReconnectUIDisappearTimer ~= nil then
    self.ReconnectUIDisappearTimer:UnBind()
    self.ReconnectUIDisappearTimer:Reset()
    self.ReconnectUIDisappearTimer = nil
  end
  if self.NeedReconnectLogin then
    self:OnOpenConfirmReconnectUI()
  end
end

function s_CSM_P_ReconnectTips:SetOpenConfirmReconnectUI(info)
  _SP.Logger.Log("s_CSM_P_ReconnectTips:SetOpenConfirmReconnectUI")
  self.NeedReconnectLogin = true
  self.NetworkErrorInfo = info
  self.IsReconnecting = false
  self:OnDisappearTryReconnectUI()
end

function s_CSM_P_ReconnectTips:OnOpenConfirmReconnectUI()
  self.NeedReconnectLogin = false
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1019900004)
  local tips = _SP.MultiLanguageManager:GetLanguageTransData(1000100003)
  args.content = _SP.NetWork:AppendNetworkError(string.format(tips), self.NetworkErrorInfo)
  args.luaObject = self
  args.confirmCallBack = self.OnClickConfirmReconnectUI
  args.closeCallBack = self.OnClickCloseReconnectUI
  _SP.UIManager:ShowCommonDialogWidget_Hover(args)
end

function s_CSM_P_ReconnectTips:OnClickConfirmReconnectUI()
  _SP.NetWork:ReturnToStartUp()
end

function s_CSM_P_ReconnectTips:OnClickCloseReconnectUI()
  _SP.NetWork:ReturnToStartUp()
end

return s_CSM_P_ReconnectTips
