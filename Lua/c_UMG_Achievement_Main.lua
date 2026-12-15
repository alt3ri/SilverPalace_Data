local c_UMG_Achievement_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Achievement_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_Affirm_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Btn_Affirm_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_Affirm_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Achievement_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Achievement_integral_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_GoldMedal_integral_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_SilverMedal_integral_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_BronzeMedal_integral_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader("c_UMG_HorseRaceUI_SelectRaceTrack_Main")
  self.BindInitialized = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CircleView_EntryList.BP_OnEntryInitialized, self, self.OnAchieveMainListInitialized)
  self.BindReleased = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CircleView_EntryList.BP_OnEntryReleased, self, self.OnAchieveMainListEntryReleased)
  self.BindItemAttached = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CircleView_EntryList.BP_OnItemAttached, self, self.OnAchieveMainItemAttached)
  self.Data_Module = self:GetOtherSubModule("Achievement")
  self.BindAchievementUpdate = self.Data_Module:RegisterAchievementUpdate(self, self.AchievementUpdate)
  self.SysAchievementMainUI = self:GetSubModuleSystem("AchievementMainUISys")
  self.SysAchievementListUI = self:GetSubModuleSystem("AchievementListUISys")
  self:InitStaticTrans()
  self.BindClickEvents = {}
  self.BindHoverEvents = {}
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.RedDotLv1RegisterIdMap = {}
  self.WidgetBP.Btn_Left.Key_Console:WBPSetText("<img id=\"Gamepad_LeftShoulder\"/>")
  self.WidgetBP.Btn_Right.Key_Console:WBPSetText("<img id=\"Gamepad_RightShoulder\"/>")
  self.ActiveEntryWidgetMap = {}
  self.bSkipEntryCommonOut = false
end

function c_UMG_Achievement_Main:OnUnInitialize()
  if self.BindAchievementUpdate then
    self.Data_Module:UnRegisterAchievementUpdate(self.BindAchievementUpdate)
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.WidgetBP and self.WidgetBP.CircleView_EntryList then
    self.WidgetBP.CircleView_EntryList:ClearItems()
  end
  for _, v in pairs(self.BindClickEvents) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.BindHoverEvents) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self:UnRegisterAllRedDotWidgets()
end

function c_UMG_Achievement_Main:OnShow()
  self:AchievementUpdate()
  self.SysAchievementMainUI:TrackOnAchievementMainExposure()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group, 1, false)
  local LevelOneIdSort = self.SysAchievementMainUI:GetLevelOneIdSort()
  if #LevelOneIdSort > 0 then
    self.DefaultIndex = LevelOneIdSort[1]
  end
  for _, Widget in pairs(self.ActiveEntryWidgetMap) do
    self:TryPlayEntryCommonIn(Widget)
  end
  local PrimaryTabIndex = self.SysAchievementListUI:GetPrimaryTabIndex()
  if PrimaryTabIndex then
    self.WidgetBP.CircleView_EntryList:BP_SetSelectedItem(PrimaryTabIndex - 1)
  end
end

function c_UMG_Achievement_Main:BindEvent_Btn_Left_ButtonClickedEvent()
  if not self.DefaultIndex then
    return
  end
  _SP.Logger.Log("c_UMG_Achievement_Main_Base:BindEvent_Btn_Left_ButtonClickedEvent")
  self.DefaultIndex = self.DefaultIndex + 1
  if 0 == self.DefaultIndex then
    self.DefaultIndex = 1
  end
  self.WidgetBP.CircleView_EntryList:SetAttachedItemByIndex(self.DefaultIndex)
end

function c_UMG_Achievement_Main:BindEvent_Btn_Right_ButtonClickedEvent()
  if not self.DefaultIndex then
    return
  end
  _SP.Logger.Log("c_UMG_Achievement_Main_Base:BindEvent_Btn_Right_ButtonClickedEvent")
  self.DefaultIndex = self.DefaultIndex - 1
  if 0 == self.DefaultIndex then
    self.DefaultIndex = -1
  end
  self.WidgetBP.CircleView_EntryList:SetAttachedItemByIndex(self.DefaultIndex)
end

function c_UMG_Achievement_Main:InitItems()
  local LevelOneIdSort = self.SysAchievementMainUI:GetLevelOneIdSort()
  self.WidgetBP.CircleView_EntryList:BP_SetListItems(#LevelOneIdSort)
end

function c_UMG_Achievement_Main:OnAchieveMainListInitialized(DelegateID, Index, Widget)
  _SP.Logger.LogFormat("[c_UMG_Achievement_Main] OnAchieveMainListInitialized - Index: %s", tostring(Index))
  local LevelOneIdSort = self.SysAchievementMainUI:GetLevelOneIdSort()
  if not Widget then
    return
  end
  local LuaIndex = Index + 1
  local ItemId = LevelOneIdSort[LuaIndex]
  local ItemInfo = self.SysAchievementMainUI:GetAchievementItemInfoByIndexN(ItemId)
  self.IconLoader:LoadIcon(ItemInfo.IconPath, self, self.OnLoadItemIcon, ItemId, Widget)
  self.IconLoader:LoadIcon(ItemInfo.IconSelectPath, self, self.OnLoadItemSelectIcon, ItemId, Widget)
  self.IconLoader:LoadIcon(ItemInfo.IconHoverPath, self, self.OnLoadItemHoverIcon, ItemId, Widget)
  self.IconLoader:LoadIcon(ItemInfo.TabIconPath, self, self.OnLoadItemTabIcon, ItemId, Widget)
  local RhText = _SP.MultiLanguageManager:GetLanguageTransData(ItemInfo.NameId)
  Widget.RhTxt_Title:SetText(RhText)
  Widget.SPTxt_ProgressValue:SetText(ItemInfo.PercentStr)
  Widget.Img_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.BindClickEvents[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickedMainEntry, LuaIndex)
  self.BindHoverEvents[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnHovered, self, self.OnMainEntryHover, LuaIndex)
  self:RegisterRedDotLv1(LuaIndex, ItemId, Widget)
  self.ActiveEntryWidgetMap[LuaIndex] = Widget
  self:TryPlayEntryCommonIn(Widget)
end

function c_UMG_Achievement_Main:OnLoadItemIcon(TextureAsset, IndexN, Widget)
  _SP.Logger.LogFormat("[c_UMG_Achievement_Main] OnLoadItemIcon - Index: %s", tostring(IndexN))
  if not TextureAsset or not Widget then
    return
  end
  Widget.MainIcon = TextureAsset
  local Material = Widget.Img_Icon:GetDynamicMaterial()
  if Material then
    Material:SetTextureParameterValue("BaseColorTexture", TextureAsset)
  end
end

function c_UMG_Achievement_Main:OnLoadItemSelectIcon(TextureAsset, IndexN, Widget)
  _SP.Logger.LogFormat("[c_UMG_Achievement_Main] OnLoadItemSelectIcon - Index: %s", tostring(IndexN))
  if not TextureAsset or not Widget then
    return
  end
  Widget.MainIconSelect = TextureAsset
  local MaterialDisappear = Widget.E_Img_Icon_Disappear:GetDynamicMaterial()
  if MaterialDisappear then
    MaterialDisappear:SetTextureParameterValue("BaseColorTexture", TextureAsset)
  end
  local Material = Widget.Img_Select:GetDynamicMaterial()
  if Material then
    Material:SetTextureParameterValue("BaseColorTexture", TextureAsset)
  end
end

function c_UMG_Achievement_Main:OnLoadItemHoverIcon(TextureAsset, IndexN, Widget)
  _SP.Logger.LogFormat("[c_UMG_Achievement_Main] OnLoadItemHoverIcon - Index: %s", tostring(IndexN))
  if not TextureAsset or not Widget then
    return
  end
  Widget.MainIconHover = TextureAsset
  Widget.Img_Hover:SetBrushFromTexture(TextureAsset)
end

function c_UMG_Achievement_Main:OnLoadItemTabIcon(TextureAsset, IndexN, Widget)
  _SP.Logger.LogFormat("[c_UMG_Achievement_Main] OnLoadItemTabIcon - Index: %s", tostring(IndexN))
  if not TextureAsset or not Widget then
    return
  end
  Widget.TabIcon = TextureAsset
  Widget.Img_AchievementIcon:SetBrushFromTexture(TextureAsset)
end

function c_UMG_Achievement_Main:OnClickedMainEntry(DelegateID, LuaIndex)
  _SP.Logger.LogFormat("[c_UMG_Achievement_Main] OnClickedMainEntry - Index: %s", tostring(LuaIndex))
  self:OnClicked_Item(LuaIndex)
end

function c_UMG_Achievement_Main:OnMainEntryHover(DelegateID, LuaIndex)
  _SP.Logger.LogFormat("[c_UMG_Achievement_Main] OnMainEntryHover - Index: %s", tostring(LuaIndex))
end

function c_UMG_Achievement_Main:OnAchieveMainItemAttached(DelegateID, Index, Widget)
  _SP.Logger.LogFormat("[c_UMG_Achievement_Main] OnAchieveMainItemAttached - Index: %s", tostring(Index))
end

function c_UMG_Achievement_Main:OnAchieveMainListEntryReleased(DelegateID, Index)
  _SP.Logger.LogFormat("[c_UMG_Achievement_Main] OnAchieveMainListEntryReleased - Index: %s", tostring(Index))
  local LuaIndex = Index + 1
  if self.BindClickEvents[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindClickEvents[LuaIndex])
    self.BindClickEvents[LuaIndex] = nil
  end
  if self.BindHoverEvents[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindHoverEvents[LuaIndex])
    self.BindHoverEvents[LuaIndex] = nil
  end
  self:UnRegisterRedDotLv1(LuaIndex)
  self.ActiveEntryWidgetMap[LuaIndex] = nil
end

function c_UMG_Achievement_Main:AchievementUpdate()
  if not self.bIsShow then
    return
  end
  local Achievement_Sum, Achievement_RareHigh, Achievement_RareMiddle, Achievement_RareLow = self.SysAchievementMainUI:GetAchievementSumStr()
  self:SetWidgetLuaBindingValue("Txt_Achievement_integral_Text", Achievement_Sum)
  self:SetWidgetLuaBindingValue("Txt_GoldMedal_integral_Text", Achievement_RareHigh)
  self:SetWidgetLuaBindingValue("Txt_SilverMedal_integral_Text", Achievement_RareMiddle)
  self:SetWidgetLuaBindingValue("Txt_BronzeMedal_integral_Text", Achievement_RareLow)
  if self.SysAchievementMainUI:IsExistClaimableReward() then
    self:SetWidgetLuaBindingValue("UMG_Common_Btn_Affirm_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("UMG_Common_Btn_Affirm_Visibility", UE.ESlateVisibility.Collapsed)
  end
  self:InitItems()
end

function c_UMG_Achievement_Main:OnHidden()
  if self.bSkipEntryCommonOut then
    self.bSkipEntryCommonOut = false
    return
  end
  self:PlayEntryCommonOut()
end

function c_UMG_Achievement_Main:InitStaticTrans()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", 1010100026)
  self:SetWidgetLuaBindingLocalizedText("Txt_Achievement_Name_Text", 1010202001)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Btn_Affirm_Text_Info_Text", 1010202002)
end

function c_UMG_Achievement_Main:InitDragInfo()
  local ViewportSize = UE.UWidgetLayoutLibrary.GetViewportSize(_SP.GetWorld())
  self.ViewportScale = UE.UWidgetLayoutLibrary.GetViewportScale(_SP.GetWorld())
  self.DragPosDifX = ViewportSize.X / self.ViewportScale - 4160
  self.MiddleSlot = UE.UWidgetLayoutLibrary.SlotAsOverlaySlot(self.WidgetBP.Middle)
end

function c_UMG_Achievement_Main:OnClicked_Item(IndexN)
  _SP.Logger.LogFormat("c_UMG_Achievement_Main:OnClicked_Item Index N: %s", tostring(IndexN))
  self.SysAchievementMainUI:EnterListUI(IndexN)
  self.SysAchievementListUI:SetPrimaryTabIndex(IndexN)
  local LevelOneIdSort = self.SysAchievementMainUI:GetLevelOneIdSort()
  local CategoryID = LevelOneIdSort[IndexN]
  self.SysAchievementMainUI:TrackOnAchievementMainClick("2", CategoryID)
end

function c_UMG_Achievement_Main:OnPressed_Item(IndexN)
  _SP.Logger.Log("c_UMG_Achievement_Main:OnPressed_Item")
  local VarName = "UMGAchievementItem" .. tostring(IndexN)
  self.WidgetBP[VarName]:PlayAnimation(self.WidgetBP[VarName].Click)
end

function c_UMG_Achievement_Main:OnReleased_Item(IndexN)
  _SP.Logger.Log("c_UMG_Achievement_Main:OnReleased_Item")
  local VarName = "UMGAchievementItem" .. tostring(IndexN)
  self.WidgetBP[VarName]:PlayAnimation(self.WidgetBP[VarName].Click, 0, 1, 1)
end

function c_UMG_Achievement_Main:OnHovered_Item(IndexN)
  _SP.Logger.Log("c_UMG_Achievement_Main:OnHovered_Item")
  local VarName = "UMGAchievementItem" .. tostring(IndexN)
  local WidgetHere = self.WidgetBP[VarName]
  WidgetHere:PlayAnimation(WidgetHere.Hover)
  WidgetHere.Img_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Achievement_Main:OnUnhovered_Item(IndexN)
  _SP.Logger.Log("c_UMG_Achievement_Main:OnUnhovered_Item")
  local VarName = "UMGAchievementItem" .. tostring(IndexN)
  self.WidgetBP[VarName]:PlayAnimation(self.WidgetBP[VarName].Hover, 0, 1, 1)
end

function c_UMG_Achievement_Main:BindEvent_UMG_Common_Btn_Affirm_ButtonClickedEvent()
  self.SysAchievementMainUI:TrackOnAchievementMainClick("1")
  self.SysAchievementMainUI:ReqAllClaimableReward()
end

function c_UMG_Achievement_Main:BindEvent_UMGAchievementItem1_Btn_ClickArea_OnClicked()
  self:OnClicked_Item(1)
end

function c_UMG_Achievement_Main:BindEvent_UMGAchievementItem1_Btn_ClickArea_OnPressed()
  self:OnPressed_Item(1)
end

function c_UMG_Achievement_Main:BindEvent_UMGAchievementItem1_Btn_ClickArea_OnReleased()
  self:OnReleased_Item(1)
end

function c_UMG_Achievement_Main:BindEvent_UMGAchievementItem1_Btn_ClickArea_OnHovered()
  self:OnHovered_Item(1)
end

function c_UMG_Achievement_Main:BindEvent_UMGAchievementItem1_Btn_ClickArea_OnUnhovered()
  self:OnUnhovered_Item(1)
end

function c_UMG_Achievement_Main:BindEvent_UMGAchievementItem2_Btn_ClickArea_OnClicked()
  self:OnClicked_Item(2)
end

function c_UMG_Achievement_Main:BindEvent_UMGAchievementItem2_Btn_ClickArea_OnPressed()
  self:OnPressed_Item(2)
end

function c_UMG_Achievement_Main:BindEvent_UMGAchievementItem2_Btn_ClickArea_OnReleased()
  self:OnReleased_Item(2)
end

function c_UMG_Achievement_Main:BindEvent_UMGAchievementItem2_Btn_ClickArea_OnHovered()
  self:OnHovered_Item(2)
end

function c_UMG_Achievement_Main:BindEvent_UMGAchievementItem2_Btn_ClickArea_OnUnhovered()
  self:OnUnhovered_Item(2)
end

function c_UMG_Achievement_Main:BindEvent_UMGAchievementItem3_Btn_ClickArea_OnClicked()
  self:OnClicked_Item(3)
end

function c_UMG_Achievement_Main:BindEvent_UMGAchievementItem3_Btn_ClickArea_OnPressed()
  self:OnPressed_Item(3)
end

function c_UMG_Achievement_Main:BindEvent_UMGAchievementItem3_Btn_ClickArea_OnReleased()
  self:OnReleased_Item(3)
end

function c_UMG_Achievement_Main:BindEvent_UMGAchievementItem3_Btn_ClickArea_OnHovered()
  self:OnHovered_Item(3)
end

function c_UMG_Achievement_Main:BindEvent_UMGAchievementItem3_Btn_ClickArea_OnUnhovered()
  self:OnUnhovered_Item(3)
end

function c_UMG_Achievement_Main:BindEvent_UMGAchievementItem4_Btn_ClickArea_OnClicked()
  self:OnClicked_Item(4)
end

function c_UMG_Achievement_Main:BindEvent_UMGAchievementItem4_Btn_ClickArea_OnPressed()
  self:OnPressed_Item(4)
end

function c_UMG_Achievement_Main:BindEvent_UMGAchievementItem4_Btn_ClickArea_OnReleased()
  self:OnReleased_Item(4)
end

function c_UMG_Achievement_Main:BindEvent_UMGAchievementItem4_Btn_ClickArea_OnHovered()
  self:OnHovered_Item(4)
end

function c_UMG_Achievement_Main:BindEvent_UMGAchievementItem4_Btn_ClickArea_OnUnhovered()
  self:OnUnhovered_Item(4)
end

function c_UMG_Achievement_Main:BindEvent_UMGAchievementItem5_Btn_ClickArea_OnClicked()
  self:OnClicked_Item(5)
end

function c_UMG_Achievement_Main:BindEvent_UMGAchievementItem5_Btn_ClickArea_OnPressed()
  self:OnPressed_Item(5)
end

function c_UMG_Achievement_Main:BindEvent_UMGAchievementItem5_Btn_ClickArea_OnReleased()
  self:OnReleased_Item(5)
end

function c_UMG_Achievement_Main:BindEvent_UMGAchievementItem5_Btn_ClickArea_OnHovered()
  self:OnHovered_Item(5)
end

function c_UMG_Achievement_Main:BindEvent_UMGAchievementItem5_Btn_ClickArea_OnUnhovered()
  self:OnUnhovered_Item(5)
end

function c_UMG_Achievement_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.SysAchievementMainUI:TrackOnAchievementMainClick("3")
  self.SysAchievementMainUI:TryExitSystem()
end

function c_UMG_Achievement_Main:OnExitKeyExecute()
  self.bExitFromKey = true
  self.SysAchievementMainUI:TrackOnAchievementMainClick("3")
  self.SysAchievementMainUI:TryExitSystem()
  return true
end

function c_UMG_Achievement_Main:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_MouseWheel then
    local MovingVal = self.WidgetBP.DragCoefficient_MouseWheel * UIInputEvent.AxisValue.X
    return true
  end
  return false
end

function c_UMG_Achievement_Main:SetSkipEntryCommonOut(bSkip)
  self.bSkipEntryCommonOut = true == bSkip
end

function c_UMG_Achievement_Main:TryPlayEntryCommonIn(Widget)
  if not self.bIsShow then
    return
  end
  if nil == Widget or nil == Widget.Common_In then
    return
  end
  self:StopUserWidgetAnimation(Widget, "Common_In")
  self:PlayUserWidgetAnimation({WidgetBP = Widget, AnimationName = "Common_In"})
end

function c_UMG_Achievement_Main:PlayEntryCommonOut()
  for _, Widget in pairs(self.ActiveEntryWidgetMap) do
    if Widget and Widget.Common_Out then
      if Widget.Common_In then
        self:StopUserWidgetAnimation(Widget, "Common_In")
      end
      self:PlayUserWidgetAnimation({WidgetBP = Widget, AnimationName = "Common_Out"})
    end
  end
end

function c_UMG_Achievement_Main:RegisterRedDotLv1(IndexN, CategoryId, Widget)
  if not self.RedDotUIModule then
    return
  end
  if self.RedDotLv1RegisterIdMap[IndexN] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotLv1RegisterIdMap[IndexN])
  end
  if Widget and Widget.UMG_Common_RedDot then
    self.RedDotLv1RegisterIdMap[IndexN] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Achievement_CategoryTab_1, Widget.UMG_Common_RedDot, CategoryId)
  end
end

function c_UMG_Achievement_Main:UnRegisterRedDotLv1(IndexN)
  if not self.RedDotUIModule then
    return
  end
  if self.RedDotLv1RegisterIdMap[IndexN] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotLv1RegisterIdMap[IndexN])
    self.RedDotLv1RegisterIdMap[IndexN] = nil
  end
end

function c_UMG_Achievement_Main:UnRegisterAllRedDotWidgets()
  if not self.RedDotUIModule then
    return
  end
  for _, RegisterId in pairs(self.RedDotLv1RegisterIdMap) do
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterId)
  end
  self.RedDotLv1RegisterIdMap = {}
end

return c_UMG_Achievement_Main
