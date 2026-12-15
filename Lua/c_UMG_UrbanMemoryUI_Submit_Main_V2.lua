local c_UMG_UrbanMemoryUI_Submit_Main_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_UrbanMemoryUI_Submit_Main_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Image_Prop_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    SPTextBlock_OwnCount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPRichTextBlock_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPRichTextBlock_Exp_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ProgressBar_Exp_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPRich_RewardTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_ButtonState_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    SPTextBlock_MaxTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Submit_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Submit_Gray_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HandleKey_LS_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HandleKey_RewardOverview_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HandleKey_PreLevel_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HandleKey_NextLevel_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Submit_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_NextLevel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_PreLevel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_PreLevel_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_NextLevel_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Submit_Gray_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  local UrbanMemoryUIMoudle = self:GetOtherSubModule("UrbanMemoryUI")
  if UrbanMemoryUIMoudle then
    self.UrbanMemorySubmitSys = UrbanMemoryUIMoudle:GetSubModuleSystem("UrbanMemorySubmitSystem")
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.WidgetBP.Button_Submit_Gray:WBPSetDisable(true)
end

function c_UMG_UrbanMemoryUI_Submit_Main_V2:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_UrbanMemoryUI_Submit_Main_V2:OnShow()
  if not self.UrbanMemorySubmitSys then
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_Submit_Main_V2 OnShow: UrbanMemorySubmitSys is nil")
    return
  end
  local ServerData, UrbanMemoryConfig = self.UrbanMemorySubmitSys:GetLatestUrbanMemoryData()
  if not ServerData or not UrbanMemoryConfig then
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_Submit_Main_V2 OnShow: ServerData or UrbanMemoryConfig is nil")
    return
  end
  self.UrbanMemoryConfig = UrbanMemoryConfig
  self.CurLevel = ServerData.CurLevel or 0
  self.CurExp = ServerData.CurExp or 0
  self.CurCoreItemNum = ServerData.CurCoreItemNum or 0
  self.MaxLevel = _SP.SPUtil.CountTableNum(self.UrbanMemoryConfig.LevelConfig) or 0
  self.CurLookLevel = math.min(self.CurLevel + 1, self.MaxLevel)
  local MaxCanGetLevel = self.UrbanMemorySubmitSys:GetMaxRewardLevel()
  if MaxCanGetLevel > 0 then
    self.CurLookLevel = math.min(MaxCanGetLevel, self.MaxLevel)
  end
  self:UpdateSubmitStaticContent()
  self:UpdateSubmitDynamicContext()
  self:UpdateOverViewContext()
end

function c_UMG_UrbanMemoryUI_Submit_Main_V2:OnHidden()
end

function c_UMG_UrbanMemoryUI_Submit_Main_V2:RefreshAfterSubmit()
  local ServerData, _ = self.UrbanMemorySubmitSys:GetLatestUrbanMemoryData()
  if not ServerData then
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_Submit_Main_V2:RefreshAfterSubmit: ServerData is nil")
    return
  end
  local CurNewLevel = ServerData.CurLevel or 0
  local IsLevelUp = CurNewLevel > self.CurLevel
  self.CurLevel = CurNewLevel
  self.CurExp = ServerData.CurExp or 0
  self.CurCoreItemNum = ServerData.CurCoreItemNum or 0
  self.CurLookLevel = math.min(self.CurLevel + 1, self.MaxLevel)
  self:UpdateLevelAndExp()
  self:UpdateLookLevelTextContent()
  if IsLevelUp then
    self:UpdateLookLevelRewardList()
    self:UpdateOverViewContext()
  end
  self:PlayAnimation("Up_Not")
end

function c_UMG_UrbanMemoryUI_Submit_Main_V2:UpdateSubmitStaticContent()
  local ImgPath = self.UrbanMemoryConfig.UrbanMemoryIcon or ""
  self.IconLoader:LoadIcon(ImgPath, self, self._OnImageLoadedFinish, "Image_Prop_Icon_SetBrushFromTexture")
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", self.UrbanMemoryConfig.UrbanMemoryName)
  self:SetWidgetLuaBindingLocalizedText("SPTextBlock_MaxTips_Text", 1011701016)
  self:SetWidgetLuaBindingLocalizedText("Button_Submit_Gray_Text_Info_Text", 1011701007)
end

function c_UMG_UrbanMemoryUI_Submit_Main_V2:UpdateSubmitDynamicContext()
  self:UpdateLevelAndExp()
  self:_UpdateLookLevelContent()
end

function c_UMG_UrbanMemoryUI_Submit_Main_V2:UpdateLevelAndExp()
  self:SetWidgetLuaBindingLocalizedText("SPTextBlock_OwnCount_Text", 1011701002, nil, self.CurCoreItemNum)
  self:SetWidgetLuaBindingLocalizedText("SPRichTextBlock_Level_Text", 1011701003, nil, self.CurLevel)
  local NextLevel = math.min(self.CurLevel + 1, self.MaxLevel)
  local LevelInfo = self.UrbanMemoryConfig.LevelConfig[NextLevel]
  if LevelInfo then
    local IsMaxLevel = self.CurLevel >= self.MaxLevel
    local LevelMaxExp = LevelInfo.LevelMaxExp or 1
    local ExpText = IsMaxLevel and LevelMaxExp .. "/" .. LevelMaxExp or self.CurExp .. "/" .. LevelMaxExp
    local ExpPercent = IsMaxLevel and 1 or self.CurExp / LevelMaxExp
    self:SetWidgetLuaBindingValue("SPRichTextBlock_Exp_Text", ExpText)
    self:SetWidgetLuaBindingValue("ProgressBar_Exp_Percent", ExpPercent)
  else
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_Submit_Main_V2:UpdateLevelAndExp LevelInfo is nil, UrbanMemoryID:" .. self.UrbanMemoryConfig.UrbanMemoryID .. " CurLevel:" .. self.CurLevel)
  end
end

function c_UMG_UrbanMemoryUI_Submit_Main_V2:UpdateLookLevelTextContent()
  if self.CurLookLevel > self.CurLevel then
    self:SetWidgetLuaBindingLocalizedText("SPRich_RewardTitle_Text", 1011701005, nil, self.CurLookLevel)
  elseif self.UrbanMemorySubmitSys:HasRewardClaimedByLevel(self.CurLookLevel) then
    self:SetWidgetLuaBindingLocalizedText("SPRich_RewardTitle_Text", 1011701006)
  else
    self:SetWidgetLuaBindingLocalizedText("SPRich_RewardTitle_Text", 1011701017)
  end
  self:SetWidgetLuaBindingValue("SizeBox_PreLevel_RenderOpacity", self.CurLookLevel <= 1 and 0.6 or 1)
  self:SetWidgetLuaBindingValue("Button_PreLevel_Visibility", self.CurLookLevel <= 1 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Visible)
  self:SetWidgetLuaBindingValue("SizeBox_NextLevel_RenderOpacity", self.CurLookLevel >= self.MaxLevel and 0.6 or 1)
  self:SetWidgetLuaBindingValue("Button_NextLevel_Visibility", self.CurLookLevel >= self.MaxLevel and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Visible)
  local NextLevel = math.min(self.CurLevel + 1, self.MaxLevel)
  local WidgetIndex = 0
  if self.UrbanMemorySubmitSys:HasRewardToClaim() then
    self:SetWidgetLuaBindingLocalizedText("Button_Submit_Text_Info_Text", 1011701009)
  elseif self.CurLookLevel ~= NextLevel then
    self:SetWidgetLuaBindingLocalizedText("Button_Submit_Text_Info_Text", 1011701008)
  elseif self.CurLevel == self.MaxLevel then
    WidgetIndex = 2
  elseif self.CurCoreItemNum > 0 then
    self:SetWidgetLuaBindingLocalizedText("Button_Submit_Text_Info_Text", 1011701007)
  else
    WidgetIndex = 1
  end
  self:SetWidgetLuaBindingValue("WidgetSwitcher_ButtonState_ActiveWidgetIndex", WidgetIndex)
end

function c_UMG_UrbanMemoryUI_Submit_Main_V2:UpdateLookLevelRewardList()
  local LookLevelInfo = self.UrbanMemoryConfig.LevelConfig[self.CurLookLevel]
  if not LookLevelInfo then
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_Submit_Main_V2:UpdateLookLevelRewardList LevelInfo is nil, UrbanMemoryID:" .. self.UrbanMemoryConfig.UrbanMemoryID .. " CheckLookLevelInfo:" .. self.CurLookLevel)
    return
  end
  self.LookLevelRewardList = LookLevelInfo.RewardList or {}
  self.WidgetBP.UniFallView_RewardList:BP_ResetItems(#self.LookLevelRewardList)
end

function c_UMG_UrbanMemoryUI_Submit_Main_V2:BindEvent_UniFallView_RewardList_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  if not Index then
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_Submit_Main_V2:BindEvent_UniFallView_RewardList_BP_OnEntryInitialized Index is nil")
    return
  end
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_Submit_Main_V2:BindEvent_UniFallView_RewardList_BP_OnEntryInitialized EntryController is nil")
    return
  end
  EntryController:InitView()
  local LuaIndex = Index + 1
  local RewardData = self.LookLevelRewardList[LuaIndex]
  if not RewardData then
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_Submit_Main_V2:BindEvent_UniFallView_RewardList_BP_OnEntryInitialized RewardData is nil")
    return
  end
  EntryController:SetItemID(RewardData.RewardID or 0, RewardData.RewardNum or 0)
  EntryController:BindClickedEvent_Btn_ClickArea(self, self.OnClickedRewardItem, LuaIndex)
  local IsClaimed = self.UrbanMemorySubmitSys:HasRewardClaimedByLevel(self.CurLookLevel)
  EntryController:SetTag_Slot_State(IsClaimed and "Received" or "None")
end

function c_UMG_UrbanMemoryUI_Submit_Main_V2:OnClickedRewardItem(LuaIndex)
  if not self.UrbanMemorySubmitSys:IsSubmitWidgetReady() then
    return
  end
  local PopupModule = self:GetOtherSubModule("Popup")
  if PopupModule then
    local ItemListIdsV = {}
    for _, RewardData in pairs(self.LookLevelRewardList) do
      table.insert(ItemListIdsV, RewardData.RewardID)
    end
    local args = {ItemListIds = ItemListIdsV, CurClickIndex = LuaIndex}
    PopupModule:OnShowPropsTips(args, "UrbanMemorySubmitSystem")
  end
end

function c_UMG_UrbanMemoryUI_Submit_Main_V2:BindEvent_UniFallView_RewardList_BP_OnEntryReleased(Index, Widget, EntryControllerID)
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_Submit_Main_V2:BindEvent_UniFallView_RewardList_BP_OnEntryReleased EntryController is nil")
    return
  end
  EntryController:UnBindClickedEvent_Btn_ClickArea()
end

function c_UMG_UrbanMemoryUI_Submit_Main_V2:BindEvent_Button_Submit_ButtonClickedEvent()
  if not self.UrbanMemorySubmitSys or not self.UrbanMemorySubmitSys:IsSubmitWidgetReady() then
    return
  end
  local NextLevel = math.min(self.CurLevel + 1, self.MaxLevel)
  if self.UrbanMemorySubmitSys:HasRewardToClaim() then
    self.UrbanMemorySubmitSys:ReceiveReward(self.UrbanMemoryConfig.UrbanMemoryID)
  elseif self.CurLookLevel ~= NextLevel then
    local IsRight = NextLevel < self.CurLookLevel
    self.CurLookLevel = NextLevel
    self:PlayAnimation(IsRight and "ListSwitch_ROut" or "ListSwitch_LOut")
  else
    self.UrbanMemorySubmitSys:SubmitCoreItem(self.UrbanMemoryConfig.UrbanMemoryID, self.UrbanMemoryConfig.SubmitItemID, self.CurCoreItemNum)
  end
end

function c_UMG_UrbanMemoryUI_Submit_Main_V2:BindEvent_Button_Submit_Gray_ButtonClickedEvent()
  if not self.UrbanMemorySubmitSys:IsSubmitWidgetReady() then
    return
  end
  local PopupModule = self:GetOtherSubModule("Popup")
  if PopupModule then
    PopupModule:ShowToastWidgetByID(1011701011)
  end
end

function c_UMG_UrbanMemoryUI_Submit_Main_V2:BindEvent_Button_PreLevel_OnClicked()
  if self:_SwitchLookLevel(-1) then
    self:PlayAnimation("ListSwitch_ROut")
  end
end

function c_UMG_UrbanMemoryUI_Submit_Main_V2:ListSwitch_ROut_OnAnimationEnd()
  self:_UpdateLookLevelContent("ListSwitch_LIn")
end

function c_UMG_UrbanMemoryUI_Submit_Main_V2:BindEvent_Button_NextLevel_OnClicked()
  if self:_SwitchLookLevel(1) then
    self:PlayAnimation("ListSwitch_LOut")
  end
end

function c_UMG_UrbanMemoryUI_Submit_Main_V2:ListSwitch_LOut_OnAnimationEnd()
  self:_UpdateLookLevelContent("ListSwitch_RIn")
end

function c_UMG_UrbanMemoryUI_Submit_Main_V2:BindEvent_Btn_Circle_ButtonClickedEvent()
  if not self.UrbanMemorySubmitSys:IsSubmitWidgetReady() then
    return
  end
  self.WidgetBP.UniFallView_OverViewList:BP_ScrollItemIntoView(0)
  self:PlayAnimation("List_In")
  self.WidgetBP.UniFallView_OverViewList:PlayAnimationByOrder(0.02)
end

function c_UMG_UrbanMemoryUI_Submit_Main_V2:List_In_OnAnimationEnd()
  self.WidgetBP.UniFallView_OverViewList:BP_SetSelectedItem(self.CurLevel - 1)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, true)
end

function c_UMG_UrbanMemoryUI_Submit_Main_V2:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  if self.UrbanMemorySubmitSys then
    self.UrbanMemorySubmitSys:TryExitSystem()
  end
end

function c_UMG_UrbanMemoryUI_Submit_Main_V2:UpdateOverViewContext()
  local Count = self.MaxLevel or 0
  if Count <= 0 then
    return
  end
  self.WidgetBP.UniFallView_OverViewList:BP_ResetItems(Count)
end

function c_UMG_UrbanMemoryUI_Submit_Main_V2:BindEvent_UniFallView_OverViewList_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  if not Index then
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_Submit_Main_V2:BindEvent_UniFallView_OverViewList_BP_OnEntryInitialized Index is nil")
    return
  end
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_Submit_Main_V2:BindEvent_UniFallView_OverViewList_BP_OnEntryInitialized EntryController is nil")
    return
  end
  local LuaIndex = Index + 1
  local RewardData = self.UrbanMemoryConfig.LevelConfig[LuaIndex]
  if not RewardData then
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_Submit_Main_V2:BindEvent_UniFallView_OverViewList_BP_OnEntryInitialized RewardData is nil")
    return
  end
  local RewardState = self.UrbanMemorySubmitSys:GetRewardStateByLevel(LuaIndex)
  EntryController:InitRewardData(LuaIndex, RewardData, RewardState)
end

function c_UMG_UrbanMemoryUI_Submit_Main_V2:BindEvent_UniFallView_OverViewList_BP_OnListInitFinished()
  self.WidgetBP.UniFallView_OverViewList:BP_SetSelectedItem(math.max(self.CurLevel - 1, 0))
end

function c_UMG_UrbanMemoryUI_Submit_Main_V2:BindEvent_Btn_CircleL_ButtonClickedEvent()
  if not self.UrbanMemorySubmitSys:IsSubmitWidgetReady() then
    return
  end
  self:PlayAnimation("List_Out")
end

function c_UMG_UrbanMemoryUI_Submit_Main_V2:List_Out_OnAnimationEnd()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true)
end

function c_UMG_UrbanMemoryUI_Submit_Main_V2:_OnImageLoadedFinish(TargetTexture, VMPropName)
  if TargetTexture and VMPropName then
    self:SetWidgetLuaBindingValue(VMPropName, TargetTexture)
  end
end

function c_UMG_UrbanMemoryUI_Submit_Main_V2:_SwitchLookLevel(Delta)
  if not self.UrbanMemorySubmitSys:IsSubmitWidgetReady() then
    return false
  end
  if 0 ~= Delta then
    local NewLevel = self.CurLookLevel + Delta
    if NewLevel < 1 or NewLevel > self.MaxLevel then
      return false
    end
    self.CurLookLevel = NewLevel
  end
  return true
end

function c_UMG_UrbanMemoryUI_Submit_Main_V2:_UpdateLookLevelContent(AnimName)
  self:UpdateLookLevelRewardList()
  self:UpdateLookLevelTextContent()
  if AnimName then
    self:PlayAnimation(AnimName)
  end
end

return c_UMG_UrbanMemoryUI_Submit_Main_V2
