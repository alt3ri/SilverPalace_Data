local SM_Common_VehicleUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_TabContainerUI)
SM_Common_VehicleUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_VehicleUI/SMC_Common_VehicleUI"):New()
SM_Common_VehicleUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_VehicleUI/SL_Common_VehicleUI"):New()

function SM_Common_VehicleUI:OnConstruct(MainModuleConfig)
end

function SM_Common_VehicleUI:OnInitialize(MainModuleConfig)
  self._main_frame_system = self:GetSubModuleSystem("VehicleFrame")
  self.VehicleModule = self:GetOtherSubModule("Vehicle")
  self.DataModule = self:GetOtherSubModule("Socialization")
  self.Popup = self:GetOtherSubModule("Popup")
  local SPSequenceModule = self:GetOtherSubModule("SPSequenceManager")
  local HorseTeamState = nil ~= SPSequenceModule and nil ~= SPSequenceModule.SubModuleConfig and SPSequenceModule.SubModuleConfig.HorseTeamState or nil
  if nil == HorseTeamState then
    _SP.Logger.LogWarn("SM_Common_VehicleUI:OnInitialize HorseTeamState is nil")
    self._HorseTeamStateByTabName = {}
    return
  end
  self._HorseTeamStateByTabName = {
    HorseDataUI = HorseTeamState.Attrs,
    HorseSkillTreeUI = HorseTeamState.Talent,
    HorseSkinUI = HorseTeamState.Skin
  }
end

function SM_Common_VehicleUI:OnUnInitialize()
  self.VehicleModule = nil
  self._HorseTeamStateByTabName = nil
end

function SM_Common_VehicleUI:OnTabPreActive(tab_current, tab_before)
  if self.VehicleModule ~= nil then
    self.VehicleModule:InitHorseShow()
  end
  if nil == tab_current or nil == tab_before or tab_current.Name ~= "HorseSkillTreeUI" or self.VehicleModule == nil or nil == self._HorseTeamStateByTabName then
    return
  end
  local StateID = self._HorseTeamStateByTabName[tab_current.Name]
  if nil == StateID then
    return
  end
  if not self.VehicleModule:SwitchHorseTeamState(StateID) then
    _SP.Logger.LogWarn("SM_Common_VehicleUI:OnTabPreActive failed to switch HorseTeamState, TabName=%s", tostring(tab_current.Name))
  end
end

function SM_Common_VehicleUI:OnTabPreDeActive(tab_current, tab_next)
  if nil == tab_current or nil == tab_next or nil == self.VehicleModule then
    return
  end
  if tab_current.Name == "HorseSkinUI" and tab_next.Name ~= "HorseSkinUI" and not self.VehicleModule:RestoreEquippedHorseShow() then
    _SP.Logger.LogWarn("SM_Common_VehicleUI:OnTabPreDeActive failed to restore equipped horse, NextTab=%s", tostring(tab_next.Name))
  end
  if tab_next.Name == "HorseSkillTreeUI" or nil == self._HorseTeamStateByTabName then
    return
  end
  local StateID = self._HorseTeamStateByTabName[tab_next.Name]
  if nil == StateID then
    return
  end
  if not self.VehicleModule:SwitchHorseTeamState(StateID) then
    _SP.Logger.LogWarn("SM_Common_VehicleUI:OnTabPreDeActive failed to switch HorseTeamState, TabName=%s", tostring(tab_next.Name))
  end
end

function SM_Common_VehicleUI:OnTabPostActive(tab_current, tab_before)
  local main_frame = self:GetMainFrameController()
  if nil ~= main_frame and nil ~= main_frame.RefreshCommonTopInfo then
    main_frame:RefreshCommonTopInfo(tab_current)
  end
  if nil == tab_current or nil == self.VehicleModule or nil == self._HorseTeamStateByTabName then
    return
  end
  if nil == tab_before then
    local StateID = self._HorseTeamStateByTabName[tab_current.Name]
    if nil == StateID then
      return
    end
    if not self.VehicleModule:SwitchHorseTeamState(StateID) then
      _SP.Logger.LogWarn("SM_Common_VehicleUI:OnTabPostActive failed to switch HorseTeamState, TabName=%s", tostring(tab_current.Name))
    end
  end
  if nil ~= tab_before and tab_before.Name ~= tab_current.Name then
    local TabIndexMap = self.VehicleModule.SubModuleConfig.MountTrackConfig.Tab
    local VehicleSystem = self:GetSubModuleSystem("VehicleFrame")
    local Snapshot = self.VehicleModule:GetVehicleDataSnapshot()
    local Equipped = Snapshot and Snapshot.equipped
    if nil ~= VehicleSystem and nil ~= Equipped then
      self.VehicleModule:TrackDataReport_Mount_Switch({
        source = VehicleSystem:GetTrackSource(),
        mount_id = Equipped.id,
        mount_uid = Equipped.uid,
        current_tab = TabIndexMap[tab_current.Name == "HorseDataUI" and "Attribute" or tab_current.Name == "HorseSkinUI" and "Show" or "Talent"],
        old_tab = TabIndexMap[tab_before.Name == "HorseDataUI" and "Attribute" or tab_before.Name == "HorseSkinUI" and "Show" or "Talent"]
      })
    end
  end
end

function SM_Common_VehicleUI:OnControllerFadeOutAnimationEnd(WidgetName, ControllerID, SystemType)
  if self.VehicleModule then
    self.VehicleModule:ResetHorseShow()
  end
  if self._main_frame_system then
    self._main_frame_system:_ReleaseVehicleSequence()
  end
end

function SM_Common_VehicleUI:GetMainFrameWidgetName()
  return self._main_frame_system:GetMainFrameWidgetName()
end

function SM_Common_VehicleUI:GetMainFrameController()
  return self._main_frame_system:GetMainFrameController()
end

function SM_Common_VehicleUI:RegisterMainFrameContent(controller)
  return self._main_frame_system:RegisterMainFrameContent(controller)
end

function SM_Common_VehicleUI:UnRegisterMainFrameContent(controller)
  return self._main_frame_system:UnRegisterMainFrameContent(controller)
end

function SM_Common_VehicleUI:SwitchTab(TabIndex)
  if self._main_frame_system then
    self._main_frame_system:SwitchTab(TabIndex)
  end
end

function SM_Common_VehicleUI:OpenItemPreview(ItemID)
  if self._main_frame_system == nil then
    return false
  end
  return self._main_frame_system:OpenItemPreview(ItemID)
end

function SM_Common_VehicleUI:UpdateCurrency(CurrencyID)
  self._main_frame_system:UpdateCurrency(CurrencyID)
end

function SM_Common_VehicleUI:PlayBGAnim(bPlay)
  self._main_frame_system:PlayBGAnim(bPlay)
end

function SM_Common_VehicleUI:PlayBGScrollAnim(MoveX)
  self._main_frame_system:PlayBGScrollAnim(MoveX)
end

function SM_Common_VehicleUI:ChangeSkillBG(bShow)
  self._main_frame_system:ChangeSkillBG(bShow)
end

function SM_Common_VehicleUI:SetTabShortcutKeyEnable(bEnable)
  self._main_frame_system:SetTabShortcutKeyEnable(bEnable)
end

function SM_Common_VehicleUI:UpdatePreviewAnim(bPlay)
  local main_frame = self:GetMainFrameController()
  if nil ~= main_frame and nil ~= main_frame.UpdatePreviewAnim then
    main_frame:UpdatePreviewAnim(bPlay)
  end
end

return SM_Common_VehicleUI
