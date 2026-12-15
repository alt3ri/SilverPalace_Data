local s_BW_NPCEB_HUDController = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local HUD_GROUP_KEY = "MainHUD_EncounterBattle"

function s_BW_NPCEB_HUDController:OnConstruct(waitingList)
  self.SwitchHandle = nil
  self.WorldStateEnterHandle = nil
  self.WorldStateLeaveHandle = nil
  self.LeaveBattleFinishHandle = nil
  self.DefeatHandle = nil
end

function s_BW_NPCEB_HUDController:OnInitialize(waitingList)
  self.WorldStateEnterHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.WorldStateLeaveHandle = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnLeaveWorldState)
  local Manager = self.ParentSubModule:GetSubModuleSystem("NPCEnterBattleManager")
  if Manager then
    self.LeaveBattleFinishHandle = Manager.OnLeaveBattleFinishDelegate:Register(self, self.OnLeaveBattleFinish)
    self.DefeatHandle = Manager.OnDefeatInBattleDelegate:Register(self, self.OnDefeatInBattle)
  else
    _SP.Logger.LogWarn("[NPCEB-HUD] OnInitialize, NPCEnterBattleManager is nil, fallback delegates not bound")
  end
end

function s_BW_NPCEB_HUDController:OnUnInitialize()
  if self.WorldStateEnterHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.WorldStateEnterHandle)
    self.WorldStateEnterHandle = nil
  end
  if self.WorldStateLeaveHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.WorldStateLeaveHandle)
    self.WorldStateLeaveHandle = nil
  end
  local Manager = self.ParentSubModule:GetSubModuleSystem("NPCEnterBattleManager")
  if Manager then
    if self.LeaveBattleFinishHandle then
      Manager.OnLeaveBattleFinishDelegate:UnRegister(self.LeaveBattleFinishHandle)
      self.LeaveBattleFinishHandle = nil
    end
    if self.DefeatHandle then
      Manager.OnDefeatInBattleDelegate:UnRegister(self.DefeatHandle)
      self.DefeatHandle = nil
    end
  end
  self:HideHUD()
end

function s_BW_NPCEB_HUDController:ShowHUD()
  if self.SwitchHandle then
    _SP.Logger.LogWithGFrameNumber("[NPCEB-HUD] ShowHUD: already shown, skip")
    return
  end
  _SP.Logger.LogWithGFrameNumber("[NPCEB-HUD] ShowHUD")
  self.SwitchHandle = _SP.SystemFunctionController:SwitchBackgroundGroup(HUD_GROUP_KEY, _SP.DataManager.DataEnumTypeConfig.SystemFunctionGroupSwitchReason.SystemLogic)
end

function s_BW_NPCEB_HUDController:HideHUD()
  if not self.SwitchHandle then
    return
  end
  _SP.Logger.LogWithGFrameNumber("[NPCEB-HUD] HideHUD")
  self.SwitchHandle:OnSystemExit()
  self.SwitchHandle = nil
end

function s_BW_NPCEB_HUDController:OnLeaveBattleFinish()
  _SP.Logger.LogWithGFrameNumber("[NPCEB-HUD] OnLeaveBattleFinish -> HideHUD")
  self:HideHUD()
end

function s_BW_NPCEB_HUDController:OnDefeatInBattle()
  _SP.Logger.LogWithGFrameNumber("[NPCEB-HUD] OnDefeatInBattle -> HideHUD")
  self:HideHUD()
end

function s_BW_NPCEB_HUDController:OnEnterWorldState(fromState, toState)
  if toState.EWS == UE.EWorldState.EWS_Die or toState.EWS == UE.EWorldState.EWS_Fight then
    if self.SwitchHandle then
      _SP.Logger.LogWithGFrameNumber("[NPCEB-HUD] OnEnterWorldState -> HideHUD, from=%s, to=%s", tostring(fromState and fromState.EWS), tostring(toState.EWS))
    end
    self:HideHUD()
  end
end

function s_BW_NPCEB_HUDController:OnLeaveWorldState(fromState, toState)
  if fromState.EWS == UE.EWorldState.EWS_PreFight then
    if self.SwitchHandle then
      _SP.Logger.LogWithGFrameNumber("[NPCEB-HUD] OnLeaveWorldState(PreFight) -> HideHUD, to=%s", tostring(toState and toState.EWS))
    end
    self:HideHUD()
    return
  end
  if fromState.EWS ~= UE.EWorldState.EWS_Fight then
    return
  end
  if toState.EWS == UE.EWorldState.EWS_UISystem then
    if self.SwitchHandle then
      _SP.Logger.LogWithGFrameNumber("[NPCEB-HUD] OnLeaveWorldState(Fight->UISystem) skip HideHUD (Fight still in stack)")
    end
    return
  end
  if self.SwitchHandle then
    _SP.Logger.LogWithGFrameNumber("[NPCEB-HUD] OnLeaveWorldState(Fight) -> HideHUD, to=%s", tostring(toState and toState.EWS))
  end
  self:HideHUD()
end

return s_BW_NPCEB_HUDController
