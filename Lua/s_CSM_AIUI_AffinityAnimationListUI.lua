local s_CSM_AIUI_AffinityAnimationListUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_AIUI_AffinityAnimationListUI:OnConstruct()
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.AffinityInteractionUI
  })
  self.SwitcherHandle = nil
  self.WaitingListKey = "AffinityInteractionUI_ReqAllAffinityInfo"
  self.WaitingListHandle = nil
  self._InteractID = 0
  self._NpcInstanceID = 0
  self._CharacterID = 0
  self._CharacterUID = 0
  self._bFromAffinityAssistant = false
  self._AffinityModule = nil
  self.BindIDOnAllAffinityChanged = nil
  self._BindIDOnAnimationStart = nil
  self._BindIDOnAnimationStop = nil
  self._RomanticDateModule = nil
  self._BindIDOnInteractionChanged = nil
end

function s_CSM_AIUI_AffinityAnimationListUI:OnInitialize()
  self._AffinityModule = self:GetOtherSubModule("Affinity")
  if self._AffinityModule then
    self.BindIDOnAllAffinityChanged = self._AffinityModule:RegisterOnAllAffinityChanged(self, self.OnAllAffinityChanged)
    self._BindIDOnAnimationStart = self._AffinityModule:RegisterOnAnimationStart(self, self._OnAnimationStart)
    self._BindIDOnAnimationStop = self._AffinityModule:RegisterOnAnimationStop(self, self._OnAnimationStop)
  else
    _SP.Logger.LogWarn("[AffinityInteractionUI] s_CSM_AIUI_AffinityAnimationListUI:OnInitialize Affinity module is nil; \229\165\189\230\132\159\229\186\166\230\149\176\230\141\174\229\136\183\230\150\176\228\184\142\229\138\168\228\189\156\229\188\128\229\167\139/\231\187\147\230\157\159\231\149\140\233\157\162\229\138\168\231\148\187\228\184\141\231\148\159\230\149\136")
  end
  self._RomanticDateModule = self:GetOtherSubModule("RomanticDate")
  if self._RomanticDateModule then
    self._BindIDOnInteractionChanged = self._RomanticDateModule:RegisterRomanticDateInteractionChanged(self, self._OnRomanticDateInteractionChanged)
  else
    _SP.Logger.LogWarn("[AffinityInteractionUI] s_CSM_AIUI_AffinityAnimationListUI:OnInitialize RomanticDate module is nil; \228\186\164\228\186\146\230\128\129\233\128\128\229\135\186\229\138\168\228\189\156\229\136\151\232\161\168\228\184\141\231\148\159\230\149\136")
  end
  self.AffinityAssistantModule = self:GetOtherSubModule("AffinityAssistant")
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetDisConnectedHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnNetDisconnected)
  self.NetOnEstablishHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnNetEstablish)
end

function s_CSM_AIUI_AffinityAnimationListUI:OnUnInitialize()
  self:_ReleaseWaitingList("OnUnInitialize")
  if self._AffinityModule then
    if self.BindIDOnAllAffinityChanged then
      self._AffinityModule:UnRegisterOnAllAffinityChanged(self.BindIDOnAllAffinityChanged)
    end
    if self._BindIDOnAnimationStart then
      self._AffinityModule:UnRegisterOnAnimationStart(self._BindIDOnAnimationStart)
    end
    if self._BindIDOnAnimationStop then
      self._AffinityModule:UnRegisterOnAnimationStop(self._BindIDOnAnimationStop)
    end
  end
  self.BindIDOnAllAffinityChanged = nil
  self._BindIDOnAnimationStart = nil
  self._BindIDOnAnimationStop = nil
  self._AffinityModule = nil
  if self._RomanticDateModule and self._BindIDOnInteractionChanged then
    self._RomanticDateModule:UnRegisterRomanticDateInteractionChanged(self._BindIDOnInteractionChanged)
  end
  self._BindIDOnInteractionChanged = nil
  self._RomanticDateModule = nil
  if self.NetDisConnectedHandle then
    _SP.NetWork:UnRegisterNetHandler(self.NetDisConnectedHandle)
    self.NetDisConnectedHandle = nil
  end
  if self.NetOnEstablishHandle then
    _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishHandle)
    self.NetOnEstablishHandle = nil
  end
end

function s_CSM_AIUI_AffinityAnimationListUI:OnActive()
  _SP.Logger.LogFormat("[AffinityInteractionUI] s_CSM_AIUI_AffinityAnimationListUI:OnActive")
end

function s_CSM_AIUI_AffinityAnimationListUI:OnSystemFunctionLoad(Params, WaitingList)
  self:_ReleaseWaitingList("OnSystemFunctionLoad")
  if not self._AffinityModule then
    _SP.Logger.LogWarn("[AffinityInteractionUI] s_CSM_AIUI_AffinityAnimationListUI:OnSystemFunctionLoad Affinity module is nil; skip ReqAllAffinityInfo")
    return
  end
  if WaitingList then
    _SP.Logger.Log("[AffinityInteractionUI] s_CSM_AIUI_AffinityAnimationListUI:OnSystemFunctionLoad RegisterWaitingList Key:" .. self.WaitingListKey)
    self.WaitingListHandle = WaitingList:RegisterWaitingList(self.WaitingListKey)
  end
  self._AffinityModule:ReqAllAffinityInfo()
end

function s_CSM_AIUI_AffinityAnimationListUI:OnClear(WaitingList)
  _SP.Logger.LogFormat("[AffinityInteractionUI] s_CSM_AIUI_AffinityAnimationListUI:OnClear")
  self:_ReleaseWaitingList("OnClear")
end

function s_CSM_AIUI_AffinityAnimationListUI:OnSystemFunctionActive(Params)
  Params = Params or {}
  self.SwitcherHandle = Params.SwitcherHandle
  local CharacterParams = Params.ActiveParams and Params.ActiveParams.CharacterParams
  self._InteractID = CharacterParams and CharacterParams.InteractID or 0
  self._NpcInstanceID = CharacterParams and CharacterParams.NpcInstanceID or 0
  self._CharacterID = CharacterParams and CharacterParams.CharacterID or 0
  self._CharacterUID = CharacterParams and CharacterParams.CharacterUID or 0
  self._bFromAffinityAssistant = CharacterParams and CharacterParams.bFromAffinityAssistant == true or false
  self:_LogAffinityDateDiag("Active.AfterAssign")
  _SP.Logger.LogFormat("[AffinityInteractionUI] s_CSM_AIUI_AffinityAnimationListUI:OnSystemFunctionActive InteractID:%d NpcInstanceID:%d", self._InteractID, self._NpcInstanceID)
  self.ParentSubModule:GetViewModel():OpenWidget("UMG_AffinityUI_Action_Panel")
end

function s_CSM_AIUI_AffinityAnimationListUI:OnSystemFunctionDeActive(Params)
  _SP.Logger.LogFormat("[AffinityInteractionUI] s_CSM_AIUI_AffinityAnimationListUI:OnSystemFunctionDeActive")
  self.ParentSubModule:GetViewModel():CloseWidget("UMG_AffinityUI_Action_Panel")
  if self.AffinityAssistantModule then
    self.AffinityAssistantModule:LeaveControl(self:GetInteractID())
  end
  self._InteractID = 0
  self._NpcInstanceID = 0
  self._CharacterID = 0
  self._CharacterUID = 0
  self._bFromAffinityAssistant = false
  self.SwitcherHandle = nil
  self:_LogAffinityDateDiag("DeActive.AfterClear")
  if self._RomanticDateModule then
    self._RomanticDateModule:TryUnlockFollowAssistantInteraction()
  end
end

function s_CSM_AIUI_AffinityAnimationListUI:_LogAffinityDateDiag(Stage)
end

function s_CSM_AIUI_AffinityAnimationListUI:_ReleaseWaitingList(Source)
  if self.WaitingListHandle then
    _SP.Logger.Log("[AffinityInteractionUI] s_CSM_AIUI_AffinityAnimationListUI:" .. Source .. " WaitingList OnWaitingOver Key:" .. self.WaitingListKey)
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function s_CSM_AIUI_AffinityAnimationListUI:OnAllAffinityChanged()
  self:_ReleaseWaitingList("OnAllAffinityChanged")
end

function s_CSM_AIUI_AffinityAnimationListUI:OnNetDisconnected()
  _SP.Logger.Log("[AffinityInteractionUI] s_CSM_AIUI_AffinityAnimationListUI:OnNetDisconnected")
end

function s_CSM_AIUI_AffinityAnimationListUI:OnNetEstablish()
  _SP.Logger.Log("[AffinityInteractionUI] s_CSM_AIUI_AffinityAnimationListUI:OnNetEstablish")
  if self._AffinityModule then
    self._AffinityModule:ReqAllAffinityInfo()
  end
end

function s_CSM_AIUI_AffinityAnimationListUI:ExitAffinityAnimationListUI()
  _SP.Logger.LogFormat("[AffinityInteractionUI] s_CSM_AIUI_AffinityAnimationListUI:ExitAffinityAnimationListUI")
  if self.SwitcherHandle ~= nil then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  else
    _SP.Logger.LogWarn("[AffinityInteractionUI] s_CSM_AIUI_AffinityAnimationListUI:ExitAffinityAnimationListUI SwitcherHandle is nil")
  end
end

function s_CSM_AIUI_AffinityAnimationListUI:GetCharacterID()
  return self._CharacterID
end

function s_CSM_AIUI_AffinityAnimationListUI:GetCharacterUID()
  return self._CharacterUID
end

function s_CSM_AIUI_AffinityAnimationListUI:IsFromAffinityAssistant()
  return self._bFromAffinityAssistant == true
end

function s_CSM_AIUI_AffinityAnimationListUI:GetInteractID()
  return self._InteractID
end

function s_CSM_AIUI_AffinityAnimationListUI:GetNpcInstanceID()
  return self._NpcInstanceID
end

function s_CSM_AIUI_AffinityAnimationListUI:_GetActionPanelController()
  local ViewModel = self.ParentSubModule:GetViewModel()
  if not ViewModel then
    return nil
  end
  return ViewModel:GetWidgetLuaObject("UMG_AffinityUI_Action_Panel")
end

function s_CSM_AIUI_AffinityAnimationListUI:_GetAnimationInteractionType(AnimationID)
  if not AnimationID or AnimationID <= 0 then
    return 0
  end
  local C_AffinityAnimation = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffinityAnimation)
  if not C_AffinityAnimation then
    _SP.Logger.LogCfgError("C_AffinityAnimation", nil, nil, "[AffinityInteractionUI] _GetAnimationInteractionType C_AffinityAnimation is nil")
    return 0
  end
  local ConfigRow = C_AffinityAnimation[AnimationID]
  if not ConfigRow then
    _SP.Logger.LogWarn("[AffinityInteractionUI] _GetAnimationInteractionType cant find row AnimationID:%d", AnimationID)
    return 0
  end
  return ConfigRow.InteractionType or 0
end

function s_CSM_AIUI_AffinityAnimationListUI:_OnAnimationStart(CharacterUID, AnimationID)
  local InteractionType = self:_GetAnimationInteractionType(AnimationID)
  local RomanticDateInteractionType = _SP.DataManager.DataEnumTypeConfig.RomanticDateInteractionType
  if InteractionType == RomanticDateInteractionType.SeqPerform then
    local Controller = self:_GetActionPanelController()
    if Controller then
      Controller:OnAffinityAnimationStart(CharacterUID, AnimationID)
    end
  else
    _SP.Logger.LogFormat("[AffinityInteractionUI] s_CSM_AIUI_AffinityAnimationListUI:_OnAnimationStart InteractionType:%d AnimationID:%d \230\154\130\228\184\141\229\164\132\231\144\134", InteractionType, AnimationID or 0)
  end
end

function s_CSM_AIUI_AffinityAnimationListUI:_OnAnimationStop(CharacterUID, AnimationID, BNormalStop)
  local InteractionType = self:_GetAnimationInteractionType(AnimationID)
  local RomanticDateInteractionType = _SP.DataManager.DataEnumTypeConfig.RomanticDateInteractionType
  if InteractionType == RomanticDateInteractionType.SeqPerform then
    local Controller = self:_GetActionPanelController()
    if Controller then
      Controller:OnAffinityAnimationStop(CharacterUID, AnimationID, BNormalStop)
    end
  end
end

function s_CSM_AIUI_AffinityAnimationListUI:_OnRomanticDateInteractionChanged(InteractionType, CharacterID)
  if self.SwitcherHandle == nil then
    return
  end
  local RomanticDateInteractionType = _SP.DataManager.DataEnumTypeConfig.RomanticDateInteractionType
  if InteractionType == RomanticDateInteractionType.Follow or InteractionType == RomanticDateInteractionType.HoldHand or InteractionType == RomanticDateInteractionType.RelyOn then
    self:ExitAffinityAnimationListUI()
  else
    _SP.Logger.LogFormat("[AffinityInteractionUI] s_CSM_AIUI_AffinityAnimationListUI:_OnRomanticDateInteractionChanged InteractionType:%d \230\154\130\228\184\141\229\164\132\231\144\134", InteractionType or 0)
  end
end

return s_CSM_AIUI_AffinityAnimationListUI
