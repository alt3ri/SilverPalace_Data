local c_UMG_VehicleUI_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_VehicleUI_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Tab_Primary_Moblie_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Tab_Primary_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TalentTree_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Left_Shadow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Right_Shadow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.VehicleUIModule = self:GetOtherSubModule("VehicleUI")
  self._vehicle_system = self:GetSubModuleSystem("VehicleFrame")
  self.HorseSkillTreeUIModule = self:GetOtherSubModule("HorseSkillTreeUI")
  self.ScrollStartOffsetX = 1300
end

function c_UMG_VehicleUI_Main:OnUnInitialize()
  self:StopUserWidgetAnimation(self.WidgetBP, "PreviewAnim1")
  self._OpenReason = nil
end

function c_UMG_VehicleUI_Main:OnShow()
  self:StopUserWidgetAnimation(self.WidgetBP, "PreviewAnim1")
  self:SetWidgetLuaBindingValue("UMG_Common_Top_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:ApplyTabVisibility()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", 1671000024)
  self.UMG_Common_Top = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top)
  if self.UMG_Common_Top then
    self.UMG_Common_Top:BindCloseBtnClick(self, self.BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent)
  end
  self:SetWidgetLuaBindingValue("Img_Mask_Visibility", 3 == _SP.GameSettingSystem:GetCurrentInputDevice() and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_VehicleUI_Main:OnHidden()
  self:StopUserWidgetAnimation(self.WidgetBP, "PreviewAnim1")
end

function c_UMG_VehicleUI_Main:LoadData(OpenReason)
  self._OpenReason = OpenReason
  if not self._vehicle_system:IsSingleItemPreview() then
    self:SetupTopTab()
  end
  if OpenReason == _SP.DataManager.DataEnumTypeConfig.VehicleOpenReason.Ability then
    self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_Title_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("UMG_Common_Tab_Primary_PC_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    if self.WidgetBP and self.WidgetBP.UMG_Common_Frame_Panel and self.WidgetBP.UMG_Common_Frame_Panel.Slot_TabLPrimary then
      self.WidgetBP.UMG_Common_Frame_Panel.Slot_TabLPrimary:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  elseif OpenReason == _SP.DataManager.DataEnumTypeConfig.VehicleOpenReason.Skin then
    self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_Title_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_Common_Tab_Primary_PC_Visibility", UE.ESlateVisibility.Collapsed)
    if self.WidgetBP and self.WidgetBP.UMG_Common_Frame_Panel and self.WidgetBP.UMG_Common_Frame_Panel.Slot_TabLPrimary then
      self.WidgetBP.UMG_Common_Frame_Panel.Slot_TabLPrimary:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  self:ApplyTabVisibility()
end

function c_UMG_VehicleUI_Main:ApplyTabVisibility()
  if self._vehicle_system == nil then
    return
  end
  local bHideTabs = self._vehicle_system:IsSingleItemPreview() or self._OpenReason == _SP.DataManager.DataEnumTypeConfig.VehicleOpenReason.Skin
  local Visibility = bHideTabs and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  self:SetWidgetLuaBindingValue("UMG_Common_Tab_Primary_PC_Visibility", Visibility)
  self:SetWidgetLuaBindingValue("UMG_Common_Tab_Primary_Moblie_Visibility", self._vehicle_system:IsSingleItemPreview() and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  if self.WidgetBP and self.WidgetBP.UMG_Common_Frame_Panel and self.WidgetBP.UMG_Common_Frame_Panel.Slot_TabLPrimary then
    self.WidgetBP.UMG_Common_Frame_Panel.Slot_TabLPrimary:SetVisibility(Visibility)
  end
end

function c_UMG_VehicleUI_Main:Common_In_OnAnimationEnd()
  c_UMG_VehicleUI_Main.Super.Common_In_OnAnimationEnd(self)
  self:ApplyTabVisibility()
end

function c_UMG_VehicleUI_Main:GetPrimaryTabController()
  local TabWidget
  TabWidget = self.WidgetBP and self.WidgetBP.UMG_Common_Tab_Primary_PC
  if not TabWidget then
    return nil
  end
  return self.ViewModel:GetWidgetLuaObjectByUserWidget(TabWidget)
end

function c_UMG_VehicleUI_Main:SetupTopTab()
  local TabController = self:GetPrimaryTabController()
  if not TabController or not TabController.FormatView then
    _SP.Logger.LogWarn("c_UMG_VehicleUI_Main:SetupTopTab Tab controller is nil")
    return
  end
  if not self._vehicle_system then
    _SP.Logger.LogWarn("c_UMG_VehicleUI_Main:SetupTopTab self._vehicle_system is nil")
    return
  end
  local Table = self._vehicle_system:GetVehicleConfig()
  if not Table then
    _SP.Logger.LogWarn("c_UMG_VehicleUI_Main:SetupTopTab C_VehicleUITable is nil")
    return
  end
  local RedDotList = {}
  local TabIconList = {}
  for Index, TabData in ipairs(Table or {}) do
    TabIconList[#TabIconList + 1] = TabData.TabIcon
    if TabData.TabName == "HorseSkillTreeUI" then
      table.insert(RedDotList, {
        RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Vehicle_SkillTreeTab_Normal,
        DynamicID = TabData.SortWeight
      })
    else
      table.insert(RedDotList, {
        RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Vehicle_Tab_New,
        DynamicID = TabData.SortWeight
      })
    end
  end
  local SelectIndex = self._vehicle_system:GetCurTabIndex() or 1
  TabController:FormatView({
    IconPathList = TabIconList,
    SelectIndex = SelectIndex,
    OnTabSelected = function(Index)
      self:OnTopTabSelected(Index)
    end,
    RedDotInfoList = RedDotList
  })
end

function c_UMG_VehicleUI_Main:SetTabShortcutKeyEnable(bEnable)
  local TabController = self:GetPrimaryTabController()
  if not TabController then
    _SP.Logger.LogWarn("c_UMG_VehicleUI_Main:SetTabShortcutKeyEnable Tab controller is nil")
    return
  end
  if TabController and TabController.SetShortcutKeyEnable then
    TabController:SetShortcutKeyEnable(bEnable)
  end
end

function c_UMG_VehicleUI_Main:OnTopTabSelected(TabIndex)
  if self._vehicle_system and self._vehicle_system:IsSingleItemPreview() then
    return
  end
  if self.VehicleUIModule then
    self.VehicleUIModule:SwitchTab(TabIndex)
  end
end

function c_UMG_VehicleUI_Main:RefreshCommonTopInfo()
  if not self._vehicle_system then
    _SP.Logger.LogWarn("c_UMG_VehicleUI_Main:RefreshCommonTopInfo self._vehicle_system is nil")
    return
  end
  local SkinConfig = self._vehicle_system:GetVehicleConfigByTabIndex(self._vehicle_system:GetCurTabIndex())
  if not SkinConfig then
    _SP.Logger.LogWarn("c_UMG_VehicleUI_Main:RefreshCommonTopInfo GetVehicleSkinConfigRow is nil")
    return
  end
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", SkinConfig.Name)
  self:SetWidgetLuaBindingValue("TalentTree_Bg_Visibility", SkinConfig.TabName == "HorseSkillTreeUI" and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:UpdateFeatureKey()
  self:UpdateCurrencyList()
end

function c_UMG_VehicleUI_Main:UpdateFeatureKey()
  local TopInfoController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
  if not TopInfoController then
    return
  end
  local CurFeatureKey = self._vehicle_system:GetCurFeatureKey()
  if CurFeatureKey and TopInfoController.SetFeatureKey then
    TopInfoController:SetFeatureKey(tostring(CurFeatureKey))
  end
end

function c_UMG_VehicleUI_Main:UpdateCurrencyList(CurrencyID)
  local TopInfoController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
  if not TopInfoController then
    return
  end
  if TopInfoController.SetCurrencyInfoList then
    local CurrencyListInfo = {ItemID = CurrencyID, bShowAddButton = false}
    TopInfoController:SetCurrencyInfoList(CurrencyID and {CurrencyListInfo} or nil)
  end
end

function c_UMG_VehicleUI_Main:UpdatePreviewAnim(bPlay)
  if not self.WidgetBP.PreviewAnim1 then
    return
  end
  local PlayMode = bPlay and 0 or 1
  self:SetWidgetLuaBindingValue("UMG_Common_Top_Visibility", UE.ESlateVisibility.HitTestInvisible)
  self:SetWidgetLuaBindingValue("UMG_Common_Tab_Primary_Moblie_Visibility", UE.ESlateVisibility.HitTestInvisible)
  self:PlayUserWidgetAnimation({
    WidgetBP = self.WidgetBP,
    AnimationName = "PreviewAnim1",
    LuaObject = self,
    Callback = self.OnPreviewAnimationFinished,
    CallbackParams = {bPlay},
    AnimationParams = {
      StartAtTime = 0,
      NumLoopsToPlay = 1,
      PlayMode = PlayMode,
      RestoreState = false,
      PlaybackSpeed = 1
    }
  })
  if self._vehicle_system and self._vehicle_system:IsSingleItemPreview() then
    self:ApplyTabVisibility()
  end
end

function c_UMG_VehicleUI_Main:OnPreviewAnimationFinished(bPlay)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_Visibility", bPlay and UE.ESlateVisibility.Hidden or UE.ESlateVisibility.SelfHitTestInvisible)
  self:ApplyTabVisibility()
  if bPlay and not self._vehicle_system:IsSingleItemPreview() then
    self:SetWidgetLuaBindingValue("UMG_Common_Tab_Primary_Moblie_Visibility", UE.ESlateVisibility.Hidden)
  end
end

function c_UMG_VehicleUI_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  if self._vehicle_system then
    self._vehicle_system:TryExitSystem()
  else
    _SP.Logger.LogWarn("c_UMG_VehicleUI_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent VehicleUIModule is nil")
  end
end

function c_UMG_VehicleUI_Main:PlayBGAnim(bPlay)
  local Anim = bPlay and self.WidgetBP.TalentTree_Bg.SkillTree_In or self.WidgetBP.TalentTree_Bg.SkillTree_Out
  if not Anim then
    return
  end
  self.WidgetBP.TalentTree_Bg:PlayAnimation(Anim)
  if not bPlay then
    return
  end
  self.CurMoveX = self.ScrollStartOffsetX or 0
  self:PlayBGScrollAnim()
end

function c_UMG_VehicleUI_Main:PlayBGScrollAnim(MoveX)
  local Widget = self.WidgetBP.TalentTree_Bg
  local Anim = nil ~= Widget and self.WidgetBP.TalentTree_Bg.ScrollAnim
  if not (nil ~= Widget and nil ~= Anim and self.HorseSkillTreeUIModule and self.HorseSkillTreeUIModule.SubSystems) or not self.HorseSkillTreeUIModule.SubSystems.SkillTreeSystem then
    return
  end
  local SkillTreeSystem = self._skill_tree_system
  if nil == SkillTreeSystem then
    SkillTreeSystem = self.HorseSkillTreeUIModule.SubSystems.SkillTreeSystem
    self._skill_tree_system = SkillTreeSystem
  end
  if nil == SkillTreeSystem or type(SkillTreeSystem.GetNodeScrollRange) ~= "function" then
    return
  end
  local MaxLength = SkillTreeSystem:GetNodeScrollRange() + self.ScrollStartOffsetX or 0
  if nil == MaxLength or MaxLength <= 0 then
    return
  end
  local EndTime = Anim:GetEndTime()
  self.CurMoveX = (self.CurMoveX or self.ScrollStartOffsetX or 0) - (tonumber(MoveX) or 0)
  if self.CurMoveX < 0 then
    self.CurMoveX = 0
  elseif MaxLength < self.CurMoveX then
    self.CurMoveX = MaxLength
  end
  local CurTime = self.CurMoveX / MaxLength * EndTime
  Widget:PlayAnimation(Anim, CurTime)
  Widget:PauseAnimation(Anim)
end

function c_UMG_VehicleUI_Main:ChangeSkillBG(bShow)
  local Visibility = bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("Img_Left_Shadow_Visibility", Visibility)
  self:SetWidgetLuaBindingValue("Img_Right_Shadow_Visibility", Visibility)
end

return c_UMG_VehicleUI_Main
