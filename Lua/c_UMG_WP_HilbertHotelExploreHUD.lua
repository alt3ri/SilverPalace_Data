local c_UMG_WP_HilbertHotelExploreHUD = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_HilbertHotelExploreHUD:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    HUD_Team_AvatarSlot_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HUD_Team_AvatarSlot_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HUD_Team_Img_Line_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HUD_Team_AvatarSlot_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HUD_Team_Img_Line_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HUD_Team_AvatarSlot_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.WidgetBinding.HUD_Team_AvatarSlot_1_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.HUD_Team_AvatarSlot_2_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.HUD_Team_AvatarSlot_3_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.HUD_Team_AvatarSlot_4_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.HUD_Team_Img_Line_3_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.HUD_Team_Img_Line_4_Visibility = UE.ESlateVisibility.Collapsed
  self.HeroGemSlotInfoGroup = {}
  self.StepTypeMap = {}
  self.MainSystem = self:GetSubModuleSystem("Main")
  if self.MainSystem then
    self.OnInitDataFinishHandle = self.MainSystem.MultiCastDelegate_InitDataFinish:Register(self, self.OnInitDataFinish)
  end
  self.WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  if self.WantedPosterGameplayModule then
    self.OnWantedPosterStepUpdateHandle = self.WantedPosterGameplayModule:RegisterStepUpdateEvent(self, self.UpdateProgress)
  end
  self.PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  self.CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if self.PlayerDetailDataModule then
    self.OnTmpTeamGemDataChangeHandle = self.PlayerDetailDataModule:RegisterOnTmpTeamGemDataChange(self, self.UpdateGemData)
  end
  self.WantedPosterGemSystemModule = self:GetOtherSubModule("WantedPosterGemSystem")
  if self.PlatformUIModule then
    self.HUDInfoController = self.PlatformUIModule:GetWidgetController("WantedPoster_HUDInfo", self.WidgetBP.HUD_Info)
  end
end

function c_UMG_WP_HilbertHotelExploreHUD:OnUnInitialize()
  if self.WantedPosterGameplayModule then
    self.WantedPosterGameplayModule:UnregisterStepUpdateEvent(self.OnWantedPosterStepUpdateHandle)
  end
  if self.PlayerDetailDataModule then
    self.PlayerDetailDataModule:UnRegisterOnTmpTeamGemDataChange(self.OnTmpTeamGemDataChangeHandle)
  end
  if self.MainSystem then
    self.MainSystem.MultiCastDelegate_InitDataFinish:UnRegister(self.OnInitDataFinishHandle)
  end
  if self.HUDInfoController then
    self.HUDInfoController:Release()
    self.HUDInfoController = nil
  end
  self:UnInitTeamController()
end

function c_UMG_WP_HilbertHotelExploreHUD:OnShow()
end

function c_UMG_WP_HilbertHotelExploreHUD:OnHidden()
end

function c_UMG_WP_HilbertHotelExploreHUD:OnInitDataFinish()
  self.WantedPosterID = self.WantedPosterGameplayModule:GetWantedPosterID()
  self:InitStepTypeMap()
  self:InitTeamController()
  self:UpdateProgress()
  self:InitTeamData()
end

function c_UMG_WP_HilbertHotelExploreHUD:InitTeamController()
  if not self.WidgetBP.HUD_Team or not self.PlatformUIModule then
    return
  end
  for index = 1, 4 do
    local WidgetName = "AvatarSlot_" .. tostring(index)
    local Widget = self.WidgetBP.HUD_Team[WidgetName]
    if Widget then
      local HeroGemSlotInfo = {}
      local HeadWidget
      if 1 == index then
        if Widget.Sw_Avatar then
          Widget.Sw_Avatar:SetActiveWidgetIndex(0)
        end
        HeadWidget = Widget.UMG_MainHeadList_Item
      else
        if Widget.Sw_Avatar then
          Widget.Sw_Avatar:SetActiveWidgetIndex(1)
        end
        HeadWidget = Widget.AvatarSlot_V2
      end
      local HeroSlotController = self.PlatformUIModule:GetWidgetController("WPHH_HilbertAvatarSlot", HeadWidget)
      if HeroSlotController then
        HeroSlotController:SetHeroIndex(index, true, self)
      end
      local GemSlotControllerList = {}
      for i = 1, 3 do
        _SP.Logger.Log("UpdateMainCharacterView Parent", WidgetName)
        local GemSlotWidget = Widget["ActivatorItem_V2_" .. i]
        local GemSlotController = self.PlatformUIModule:GetWidgetController("UMG_WP_HilbertActivatorItem", GemSlotWidget)
        if GemSlotController then
          GemSlotController:SetIsMainCharacter(1 == index)
          GemSlotController:BindClickedEvent(self, self.BindEvent_UMG_WP_HilbertHotelExploreHUDTeam_UMG_Common_Btn_RoundText_ButtonClickedEvent)
          GemSlotControllerList[i] = GemSlotController
        end
      end
      HeroGemSlotInfo.Widget = Widget
      HeroGemSlotInfo.HeroSlotController = HeroSlotController
      HeroGemSlotInfo.GemSlotControllerList = GemSlotControllerList
      self.HeroGemSlotInfoGroup[index] = HeroGemSlotInfo
    else
      _SP.Logger.LogWarn("UMG_WP_HilbertHotelExploreHUDTeam Widget not found Widget", WidgetName)
    end
  end
end

function c_UMG_WP_HilbertHotelExploreHUD:UnInitTeamController()
  for _, ControllerMap in pairs(self.HeroGemSlotInfoGroup) do
    if ControllerMap.HeroSlotController then
      ControllerMap.HeroSlotController:Release()
    end
    for _, GemSlotController in pairs(ControllerMap.GemSlotControllerList) do
      GemSlotController:UnBindClickedEvent()
      GemSlotController:Release()
    end
  end
  self.HeroGemSlotInfoGroup = {}
end

function c_UMG_WP_HilbertHotelExploreHUD:InitTeamData()
  local MaxGemNumList = {}
  local WantedPosterID = 0
  if self.WantedPosterGameplayModule then
    WantedPosterID = self.WantedPosterGameplayModule:GetWantedPosterID() or 0
    local Data = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, WantedPosterID)
    if Data and Data.WantedPosterID then
      local teamData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterTable, Data.WantedPosterID)
      if teamData and teamData.GemLimit then
        MaxGemNumList = teamData.GemLimit
      end
    end
  end
  local CharacterIDList = {}
  local PlayerModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerModule and WantedPosterID then
    CharacterIDList = PlayerModule:GetCurrentCharacterTeamIDsConst_Temp(_SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED, WantedPosterID) or {}
  end
  for index, CharacterID in pairs(CharacterIDList) do
    if CharacterID and CharacterID > 0 then
      local ViewModelName = "HUD_Team_AvatarSlot_" .. index .. "_Visibility"
      local LineViewModelName = "HUD_Team_Img_Line_" .. index .. "_Visibility"
      self:SetWidgetLuaBindingValue(ViewModelName, UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue(LineViewModelName, UE.ESlateVisibility.SelfHitTestInvisible)
      local Widget = self.HeroGemSlotInfoGroup[index].Widget
      if Widget and MaxGemNumList[index] then
        Widget:SetCount(MaxGemNumList[index])
      end
    end
  end
  self:UpdateGemData()
end

function c_UMG_WP_HilbertHotelExploreHUD:UpdateGemData()
  if not self.WantedPosterGemSystemModule or not self.WantedPosterGameplayModule then
    return
  end
  local TeamGemData = self.WantedPosterGemSystemModule:GetTmpTeamGemData_WantedPoster()
  if TeamGemData then
    for index, GemData in pairs(TeamGemData) do
      local GemSlotControllerList = self.HeroGemSlotInfoGroup[index].GemSlotControllerList
      for i, GemSlotInfo in pairs(GemData) do
        local GemSlotController = GemSlotControllerList[i]
        local GemID
        if GemSlotInfo.GemID and GemSlotInfo.GemID > 0 then
          GemID = GemSlotInfo.GemID
        end
        if GemSlotController then
          GemSlotController:SetGemID(GemID)
        end
      end
    end
  end
end

function c_UMG_WP_HilbertHotelExploreHUD:InitStepTypeMap()
  self.StepTypeMap = {}
  local WantedStepInfo = self.WantedPosterGameplayModule:GetWantedStepInfo()
  local RouteID = WantedStepInfo.RouterID
  local P_WantedPosterProcessTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterProcessTable)
  if not P_WantedPosterProcessTable then
    return
  end
  for _, Config in pairs(P_WantedPosterProcessTable) do
    if Config.RouteID == RouteID and Config.StepCount then
      self.StepTypeMap[Config.StepCount] = Config.StepType
    end
  end
end

function c_UMG_WP_HilbertHotelExploreHUD:UpdateProgress()
  if self.HUDInfoController then
    self.HUDInfoController:RefreshProgress()
  end
end

function c_UMG_WP_HilbertHotelExploreHUD:BindEvent_UMG_WP_HilbertHotelExploreHUDTeam_UMG_Common_Btn_RoundText_ButtonClickedEvent()
  _SP.SystemFunctionController:SwitchMutexGroup("HilbertActivatorBagUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {BagType = 1}, false)
end

return c_UMG_WP_HilbertHotelExploreHUD
