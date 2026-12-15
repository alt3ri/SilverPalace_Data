local s_WP_WPR_Revive = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_WPR_Revive:OnConstruct()
  self.OnRevivePopupClose = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.ReviveCount = 0
end

function s_WP_WPR_Revive:OnInitialize()
end

function s_WP_WPR_Revive:OnUnInitialize()
  if self.ReviveHandle then
    _SP.NetWork:UnRegisterNetHandler(self.ReviveHandle)
    self.ReviveHandle = nil
  end
  self:CloseRevivePopup(0)
end

function s_WP_WPR_Revive:OpenRevivePopup()
  _SP.Logger.Log("s_WP_WPR_Revive:OpenRevivePopup")
  local RevivableList = self:GetRevivableCharacterIDList()
  if not RevivableList or next(RevivableList) == nil then
    _SP.Logger.Log("s_WP_WPR_Revive:OpenRevivePopup no revivable character")
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule then
      local PopupSystem = PopupModule:GetSubModuleSystem("PopupSystem")
      if PopupSystem then
        PopupSystem:ShowToastWidgetByID(1910000113)
      end
    end
    return
  end
  self.SwitcherHandle = _SP.SystemFunctionController:SwitchMutexGroup("WantedPosterReviveUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenReviveUI", {}, false)
end

function s_WP_WPR_Revive:CloseRevivePopup(CloseReason)
  _SP.Logger.LogFormat("s_WP_WPR_Revive:CloseRevivePopup -- CloseReason:%q", CloseReason)
  if self.ReviveHandle then
    _SP.Logger.Log("s_WP_WPR_Revive:CloseRevivePopup -- Waiting server response")
    return
  end
  self.OnRevivePopupClose:Broadcast(CloseReason)
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function s_WP_WPR_Revive:UpdateReviveCount(ReviveCount)
  if nil == ReviveCount then
    _SP.Logger.LogWarn("s_WP_WPR_Revive:UpdateReviveCount -- ReviveCount is nil")
    return
  end
  self.ReviveCount = ReviveCount
end

function s_WP_WPR_Revive:RequestRevive(CharacterIDs)
  if nil == CharacterIDs then
    _SP.Logger.LogWarn("s_WP_WPR_Revive:RequestRevive -- CharacterIDs is nil")
    return
  end
  if nil ~= self.ReviveHandle then
    _SP.Logger.LogWarn("s_WP_WPR_Revive:RequestRevive -- Previous Revive request still pending, ignoring new request")
    return
  end
  self.ReviveHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_REVIVE_RES.cmd, self, self.OnReviveRsp)
  local RequestBody = {character_uids = CharacterIDs}
  _SP.Logger.Log("s_WP_WPR_Revive:RequestRevive -- Sending Revive request")
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_REVIVE_REQ, RequestBody, true)
end

function s_WP_WPR_Revive:OnReviveRsp(MsgInfo)
  if self.ReviveHandle then
    _SP.NetWork:UnRegisterNetHandler(self.ReviveHandle)
    self.ReviveHandle = nil
  end
  if nil == MsgInfo then
    _SP.Logger.LogError("s_WP_WPR_Revive:OnReviveRsp -- MsgInfo is nil")
    self:CloseRevivePopup(2)
    return
  end
  if 0 == MsgInfo.result then
    _SP.Logger.Log("s_WP_WPR_Revive:OnReviveRsp -- Revive success")
    self:UpdateReviveCount(MsgInfo.revive_count)
    self:CloseRevivePopup(1)
  else
    _SP.Logger.LogWarn("s_WP_WPR_Revive:OnReviveRsp -- failed with error code:%q", MsgInfo.result)
    self:CloseRevivePopup(2)
  end
end

function s_WP_WPR_Revive:GetReviveCount()
  return self.ReviveCount or 0
end

function s_WP_WPR_Revive:GetRevivableCharacterIDList()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil == PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_WP_WPR_Revive:GetRevivableCharacterIDList -- PlayerDetailDataModule is nil")
    return {}
  end
  local CharacterIDList = PlayerDetailDataModule:GetCurrentTeamInstIDList()
  if nil == CharacterIDList then
    _SP.Logger.LogWarn("s_WP_WPR_Revive:GetRevivableCharacterIDList -- CharacterIDList is nil")
    return {}
  end
  local RevivableCharacterIDList = {}
  for _, CharacterID in pairs(CharacterIDList) do
    if CharacterID > 0 and PlayerDetailDataModule:GetCharacterCurrentHp(CharacterID) <= 0 then
      table.insert(RevivableCharacterIDList, CharacterID)
    end
  end
  return RevivableCharacterIDList
end

return s_WP_WPR_Revive
