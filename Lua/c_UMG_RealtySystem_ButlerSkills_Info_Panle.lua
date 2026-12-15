local c_UMG_RealtySystem_ButlerSkills_Info_Panle = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_ButlerSkills_Info_Panle:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_SkillName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Lv_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Lv_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Lock_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Describe_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Label_Level_Text_Effect_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Label_Level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Ol_Attribute_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Attribute_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Attribute_Up_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Ol_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Label_Reward_Text_Effect_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Sw_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Deailt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Sw_Condition_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Sw_Condition_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Img_Jump_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Bar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Jump_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CurrencyCost_Text_Cost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CurrencyCost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switcher_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Up_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Up_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Up_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Unlock_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Unlock_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Unlock_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LimitedText_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    LimitedText_Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Unlock_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Up_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Upgrade_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.ParentController = self.ViewModel:GetWidgetLuaObjectByID(self.ParentControllerID)
  self.CostItemDataList = {}
  self:SetWidgetLuaBindingLocalizedText("Btn_Up_Text_Info_Text", 1925100054)
  self:SetWidgetLuaBindingLocalizedText("Btn_Unlock_Text_Info_Text", 1925100056)
  self:SetWidgetLuaBindingLocalizedText("Label_Level_Text_Effect_Text", 1925100052)
  self:SetWidgetLuaBindingLocalizedText("Btn_Unlock_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("Btn_Up_Key_Console_WBPText", 1000001004)
  self.WidgetBP.VX_Image_Lock:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.VX_Image_Up:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_RealtySystem_ButlerSkills_Info_Panle:OnUnInitialize()
end

function c_UMG_RealtySystem_ButlerSkills_Info_Panle:OnShow()
end

function c_UMG_RealtySystem_ButlerSkills_Info_Panle:OnHidden()
end

function c_UMG_RealtySystem_ButlerSkills_Info_Panle:SetLuaBindingWidgetShow(BindingKey, bShow)
  if not BindingKey or not string.find(BindingKey, "_Visibility") then
    return
  end
  self:SetWidgetLuaBindingValue(BindingKey, bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_RealtySystem_ButlerSkills_Info_Panle:ShowSkillInfo(Data)
  if not Data or not self.ParentController then
    return
  end
  self.SkillData = Data
  local CurHouseId = self.ParentController.CurHouseId
  local SMHB = self.ParentController.SMHB
  local SysHBData = self.ParentController.SysHBData
  if not (CurHouseId and SMHB) or not SysHBData then
    return
  end
  self.WidgetBP:PlayAnimation(self.WidgetBP.Switch_In)
  local SkillData = Data.SkillData
  local DisplayConf = Data.DisplayConfig
  local IsUnlock = SkillData.Level > 0
  local DisplayLevelCap = SysHBData:GetSkillGroupLevelCap(CurHouseId, SkillData.SkillGroup)
  local IsMaxLevel = IsUnlock and DisplayLevelCap <= SkillData.Level
  self:SetWidgetLuaBindingValue("Text_Lv_Text", _SP.MultiLanguageManager:TryGetLocalizedText(1920100183, nil, IsMaxLevel and "Max" or SkillData.Level))
  self:SetLuaBindingWidgetShow("Text_Lv_Visibility", SkillData.Level > 0)
  self:SetLuaBindingWidgetShow("Img_Lock_Visibility", 0 == SkillData.Level)
  self:SetLuaBindingWidgetShow("Label_Level_Visibility", not IsMaxLevel and IsUnlock)
  self:SetLuaBindingWidgetShow("Ol_Attribute_Visibility", not IsMaxLevel and IsUnlock)
  self:SetLuaBindingWidgetShow("Ol_Reward_Visibility", not IsMaxLevel)
  self:SetLuaBindingWidgetShow("CurrencyCost_Visibility", not IsMaxLevel)
  local SkillEffectDes = SMHB:GetSkillGroupLevelEffectDesTransID(CurHouseId, Data.SkillGroup)
  local SkillEffectParamList = SMHB:GetSkillGroupLevelEffectPararm(CurHouseId, Data.SkillGroup) or {}
  if DisplayConf then
    self:SetWidgetLuaBindingLocalizedText("Text_SkillName_Text", DisplayConf.SkillName)
    local ContextStr = string.format("<Highlight>%s</>", _SP.MultiLanguageManager:TryGetLocalizedText(SkillEffectDes, nil, table.unpack(SkillEffectParamList)))
    self:SetWidgetLuaBindingValue("Text_Content_Text", ContextStr)
    self:SetWidgetLuaBindingLocalizedText("Text_Describe_Text", DisplayConf.SkillDes)
    self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", DisplayConf.SkillUpdateTitle)
  end
  if IsMaxLevel then
    self:SetSwitcherBtnActiveIndex(2)
    self:SetWidgetLuaBindingValue("LimitedText_WidgetSwitcher_ActiveWidgetIndex", 1)
    self:SetWidgetLuaBindingLocalizedText("LimitedText_Text_Limited_Text", 1920100173)
    return
  end
  local CurrentLevelCompareShowSkillEffectParam = SMHB:GetSkillGroupLevelEffectLevelCompareShowPararm(CurHouseId, Data.SkillGroup, false)
  local NextLevelCompareShowSkillEffectParam = SMHB:GetSkillGroupLevelEffectLevelCompareShowPararm(CurHouseId, Data.SkillGroup, true)
  if CurrentLevelCompareShowSkillEffectParam and NextLevelCompareShowSkillEffectParam then
    self:SetWidgetLuaBindingValue("Text_Attribute_Text", CurrentLevelCompareShowSkillEffectParam)
    self:SetWidgetLuaBindingValue("Text_Attribute_Up_Text", NextLevelCompareShowSkillEffectParam)
    self:SetLuaBindingWidgetShow("Upgrade_Visibility", true)
  else
    self:SetWidgetLuaBindingValue("Text_Attribute_Text", "")
    self:SetWidgetLuaBindingValue("Text_Attribute_Up_Text", "")
    self:SetLuaBindingWidgetShow("Upgrade_Visibility", false)
  end
  self:SetWidgetLuaBindingLocalizedText("Label_Reward_Text_Effect_Text", 0 == SkillData.Level and 1925100055 or 1925100053)
  local SMHouse = self:GetOtherSubModule("House")
  local IsOwnedHouse = nil == SMHouse or SMHouse:IsOwnedHouse(CurHouseId)
  if not IsOwnedHouse then
    self:SetSwitcherBtnActiveIndex(2)
    self:SetWidgetLuaBindingValue("LimitedText_WidgetSwitcher_ActiveWidgetIndex", 0)
    self:SetWidgetLuaBindingLocalizedText("LimitedText_Text_Limited_Text", 1920100236)
  elseif 0 == SkillData.Level then
    self:SetSwitcherBtnActiveIndex(1)
    self:SetWidgetLuaBindingValue("Btn_Unlock_bDisableNotHit", not Data.CanUpgrade or not Data.CostEnough)
  else
    self:SetSwitcherBtnActiveIndex(0)
    self:SetWidgetLuaBindingValue("Btn_Up_bDisableNotHit", not Data.CanUpgrade or not Data.CostEnough)
  end
  local UpgradeCost = SysHBData:GetSkillNextLevelUpdateCost(Data.SkillGroup)
  self:RefreshSkillCost(UpgradeCost)
  if #self.CostItemDataList > 0 then
    return
  end
  local ConditionDes, ConditionParam = SMHB:GetSkillGroupCurrentLevelConditionDescribe(CurHouseId, Data.SkillGroup, true)
  if ConditionDes then
    ConditionParam = ConditionParam or {}
    self:SetWidgetLuaBindingLocalizedText("Text_Deailt_Text", ConditionDes, nil, table.unpack(ConditionParam))
  else
    self:SetLuaBindingWidgetShow("Ol_Reward_Visibility", false)
  end
  local ConditionProgress, NeedProgress = SMHB:GetSkillGroupConditionProgressAndNeedCount(CurHouseId, Data.SkillGroup)
  local ShowCondition = ConditionProgress and NeedProgress
  local ShowProgress = ShowCondition and NeedProgress > 1
  self:SetLuaBindingWidgetShow("Panel_Bar_Visibility", ShowProgress)
  self:SetLuaBindingWidgetShow("Sw_Condition_Visibility", ShowCondition)
  if ShowCondition then
    self:SetWidgetLuaBindingValue("Sw_Condition_ActiveWidgetIndex", NeedProgress <= ConditionProgress and 1 or 0)
  end
  if ShowProgress then
    self:SetWidgetLuaBindingValue("ProgressBar_Percent", ConditionProgress / NeedProgress)
    self:SetWidgetLuaBindingValue("Text_Num_Text", string.format("%d/%d", ConditionProgress, NeedProgress))
  end
  self.JumpID = SMHB:GetSkillGroupCurrentLevelUpdateSystemJumpID(CurHouseId, Data.SkillGroup)
  local CanJump = self.JumpID and self.JumpID > 0
  self:SetLuaBindingWidgetShow("Img_Jump_Visibility", CanJump)
  self:SetWidgetLuaBindingValue("Btn_Jump_Visibility", CanJump and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_RealtySystem_ButlerSkills_Info_Panle:SetSwitcherBtnActiveIndex(Index)
  if self.WidgetBinding.Switcher_Btn_ActiveWidgetIndex ~= Index then
    self:SetWidgetLuaBindingValue("Switcher_Btn_ActiveWidgetIndex", Index)
  end
end

function c_UMG_RealtySystem_ButlerSkills_Info_Panle:RefreshSkillCost(UpgradeCost)
  self.CostItemDataList = {}
  if UpgradeCost and #UpgradeCost > 0 then
    local SM_ITR = self:GetOtherSubModule("ItemTableReader")
    local SMPlayerData = self:GetOtherSubModule("PlayerDetailDataModule")
    local bShowMoneyCost = false
    for _, CostInfo in pairs(UpgradeCost) do
      local ItemId, NeedCount = CostInfo.item_id, CostInfo.count
      local OwnCount = SMPlayerData and SMPlayerData:GetItemCount(ItemId) or 0
      local bMoney = SM_ITR and SM_ITR:GetItemMoneyType(ItemId) > 0 or false
      local IsEnough = NeedCount <= OwnCount
      if bMoney then
        local FormatStr = IsEnough and "<img id=\"Currency_%s\"/>%d" or "<img id=\"Currency_%s\"/><CommonItemSmallWarn>%d</>"
        self:SetWidgetLuaBindingValue("CurrencyCost_Text_Cost_Text", string.format(FormatStr, ItemId, NeedCount))
        bShowMoneyCost = true
        self.ParentController:SetCurrencyInfo(ItemId)
      else
        self.CostItemDataList[#self.CostItemDataList + 1] = {
          ItemId = ItemId,
          NeedCount = NeedCount,
          OwnCount = OwnCount,
          IsEnough = IsEnough
        }
      end
    end
    if #self.CostItemDataList > 0 then
      self:SetWidgetLuaBindingValue("Sw_State_ActiveWidgetIndex", 0)
      self.WidgetBP.UniFallView_Item:BP_ResetItems(#self.CostItemDataList)
    else
      self:SetWidgetLuaBindingValue("Sw_State_ActiveWidgetIndex", 1)
    end
    self:SetWidgetLuaBindingValue("CurrencyCost_Visibility", bShowMoneyCost and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("CurrencyCost_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Sw_State_ActiveWidgetIndex", 1)
  end
end

function c_UMG_RealtySystem_ButlerSkills_Info_Panle:BindEvent_UniFallView_Item_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  if not Widget or not EntryControllerID then
    return
  end
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    return
  end
  Index = Index + 1
  local ItemData = self.CostItemDataList[Index]
  if not ItemData then
    return
  end
  EntryController:InitView()
  local CountStr = string.format(ItemData.IsEnough and "%d/%d" or "<CommonItemSmallWarn>%d</>/%d", ItemData.OwnCount, ItemData.NeedCount)
  EntryController:SetItemID(ItemData.ItemId, CountStr, true)
  EntryController:BindCustomClick(self, self.OnClickItem, Index)
end

function c_UMG_RealtySystem_ButlerSkills_Info_Panle:BindEvent_UniFallView_Item_BP_OnEntryReleased(Index, Widget, EntryControllerID)
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    return
  end
  EntryController:ClearCustomClick()
end

function c_UMG_RealtySystem_ButlerSkills_Info_Panle:OnClickItem(Index)
  local SMPopup = self:GetOtherSubModule("Popup")
  if not SMPopup then
    return
  end
  local RewardTb = {}
  for _, Data in pairs(self.CostItemDataList) do
    RewardTb[#RewardTb + 1] = Data.ItemId
  end
  local args = {
    ItemListIds = RewardTb,
    CurClickIndex = Index or 1
  }
  SMPopup:OnShowPropsTips(args, "ButlerSkillCostItem")
end

function c_UMG_RealtySystem_ButlerSkills_Info_Panle:BindEvent_Btn_Jump_OnClicked()
  if not self.JumpID or 0 == self.JumpID then
    return
  end
  _SP.SystemFunctionController:ExecuteSystemJump(self.JumpID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
end

function c_UMG_RealtySystem_ButlerSkills_Info_Panle:BindEvent_Btn_Up_ButtonClickedEvent()
  if not (self.SkillData and self.SkillData.CanUpgrade and self.SkillData.CostEnough) or not self.ParentController then
    return
  end
  self.ParentController:DoSkillUpgrade()
end

function c_UMG_RealtySystem_ButlerSkills_Info_Panle:BindEvent_Btn_Unlock_ButtonClickedEvent()
  if not (self.SkillData and self.SkillData.CanUpgrade and self.SkillData.CostEnough) or not self.ParentController then
    return
  end
  self.ParentController:DoSkillUpgrade()
end

function c_UMG_RealtySystem_ButlerSkills_Info_Panle:OnSkillUnlock()
  self.WidgetBP:PlayAnimation(self.WidgetBP.Unlock_In)
end

function c_UMG_RealtySystem_ButlerSkills_Info_Panle:OnSkillUpgrade()
  self.WidgetBP:PlayAnimation(self.WidgetBP.Upgrade_In)
end

return c_UMG_RealtySystem_ButlerSkills_Info_Panle
