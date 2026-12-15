local c_asePopup_Weapon = _SP.MakeClass("Module/CommonSubModule/SubModule_GoodsClickPopup/Controller/c_UMG_PurchasePopup_Base")

function c_asePopup_Weapon:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemPopup_Icon_Icon_Prop_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemPopup_Icon_CornerTag_Discount_Text_Discount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemPopup_Icon_CornerTag_Discount_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Common_Function_Tip_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Common_Function_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Common_Function_Tip_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemPopup_Title_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemPopup_Title_Text_Desc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDesc_Text_PropDescription_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDesc_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    VerticalBox_Slider_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PurchasePopup_ExchangeCount_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PurchasePopup_ExchangeCount_Text_Price_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Common_ChangeQuantity_TextNum1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Common_ChangeQuantity_ProgressBar_ChangeCount_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Common_ChangeQuantity_Slider_ChangeCount_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Common_ChangeQuantity_Slider_ChangeCount_MinValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    Common_ChangeQuantity_Slider_ChangeCount_MaxValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    Common_ChangeQuantity_TextBlock_MaxNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveEffect_Text_EffectDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveEffect_Text_EffectName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveId_Text_Target_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemPopup_Icon_Icon_Identity_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
  self:OnInitialize_Base()
  self.Handle_MainAttrData = nil
  self.Handle_OtherAttrData = nil
end

function c_asePopup_Weapon:OnUnInitialize()
  self:OnUnInitialize_Base()
end

function c_asePopup_Weapon:OnShow()
  self:OnShow_Base()
  if self.GoodsClickPopupCommonSys.PlayerDetailDataModule == nil then
    _SP.Logger.LogWarn("c_asePopup_Weapon:OnShow : PlayerDetailDataModule is nil")
    return
  end
  self:InitGoodsTitle(self.GoodsClickPopupCommonSys:GetGoodsName())
  self:InitItemDesc()
  self:OnShowMotiveInfo(self.GoodsClickPopupCommonSys:GetGoodsItemID())
  self:RegisterTick_Base()
end

function c_asePopup_Weapon:OnHidden()
  self:OnHidden_Base()
  if self.Handle_MainAttrData then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_MainAttrData)
    self.Handle_MainAttrData = nil
  end
  if self.Handle_OtherAttrData then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_OtherAttrData)
    self.Handle_OtherAttrData = nil
  end
end

function c_asePopup_Weapon:InitItemDesc()
  local BackgroundDesc = self.GoodsClickPopupCommonSys:GetGoodsBackgroundDesc()
  if nil ~= BackgroundDesc and "" ~= BackgroundDesc and -1 ~= BackgroundDesc then
    local TextBgDesc = _SP.MultiLanguageManager:GetLanguageTransData(BackgroundDesc)
    self:SetWidgetLuaBindingValue("ItemDesc_Text_PropDescription_Text", TextBgDesc)
  else
    self:SetWidgetLuaBindingValue("ItemDesc_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_asePopup_Weapon:OnShowMotiveInfo(ItemID)
  local PlayerDetailDataModule = self.GoodsClickPopupCommonSys.PlayerDetailDataModule
  local motiveData = PlayerDetailDataModule:BuildMotivePreviewData(ItemID)
  if not motiveData or _SP.SPUtil.CountTableNum(motiveData) <= 0 then
    _SP.Logger.LogWarn("c_asePopup_Weapon:OnShowMotiveInfo : ItemID is nil")
    return
  end
  local motiveMaxLevel = PlayerDetailDataModule:GetMotiveCurrentMaxLevelByTableID(motiveData.ID, 0) or 0
  local levelText = _SP.MultiLanguageManager:GetLanguageTransData(1010700061)
  self:SetWidgetLuaBindingValue("ItemPopup_Title_Text_Desc_Text", levelText .. math.floor(motiveData.Level) .. "/" .. math.floor(motiveMaxLevel))
  local motiveIdentity = motiveData.Identity
  local identityPath = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, motiveIdentity)
  local identityIcon = identityPath and identityPath.IconPath or ""
  self:SetWidgetLuaBindingValue("ItemPopup_Icon_Icon_Identity_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.IconLoader:LoadIcon(identityIcon, self, self.OnLoadIcon, self.WidgetBP.ItemPopup_Icon.Icon_Identity)
  if self.GoodsClickPopupCommonSys:GetItemShowType() == self.ParentSubModule.SubModuleConfig.FakeMotiveShowType then
    self.WidgetBP.ItemPopup_Icon.SW_Icon:SetActiveWidgetIndex(0)
    self:SetWidgetLuaBindingValue("ItemPopup_Icon_Icon_Prop_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self.IconLoader:LoadIcon(self.GoodsClickPopupCommonSys:GetGoodsIcon(), self, self.OnLoadTexture, self.WidgetBP.ItemPopup_Icon.Icon_Prop)
  else
    self.WidgetBP.ItemPopup_Icon.SW_Icon:SetActiveWidgetIndex(2)
    local motiveIconPath = PlayerDetailDataModule:GetMotiveIconPathByTableID(motiveData.ID, motiveData.Level)
    self.IconLoader:LoadIcon(motiveIconPath, self, self.OnLoadIcon, self.WidgetBP.ItemPopup_Icon.Icon_Weapon)
  end
  local motiveAttrData = PlayerDetailDataModule:GetMotiveLevelUpAttributeByTableID(motiveData.ID, motiveData.Level, motiveData.Break, motiveData.Refine)
  table.sort(motiveAttrData, function(a, b)
    local AmainAttr = a.ID == motiveData.MainAttribute and not a.IsPercentValue
    local BmainAttr = b.ID == motiveData.MainAttribute and not b.IsPercentValue
    if AmainAttr ~= BmainAttr then
      return AmainAttr and not BmainAttr
    elseif a.order ~= b.order then
      return a.order < b.order
    elseif a.IsPercent ~= b.IsPercent then
      return a.IsPercent and not b.IsPercent
    end
    return false
  end)
  local mainMotiveAttr = {}
  local otherMotiveAttr = {}
  for _, attr in pairs(motiveAttrData) do
    if attr.ID == motiveData.MainAttribute then
      mainMotiveAttr[_SP.SPUtil.CountTableNum(mainMotiveAttr) + 1] = {
        Name = attr.ShowName,
        Value = attr.ValueAfter,
        IconPath = attr.Icon
      }
    else
      otherMotiveAttr[_SP.SPUtil.CountTableNum(otherMotiveAttr) + 1] = {
        Name = attr.ShowName,
        Value = attr.ValueAfter,
        IconPath = attr.Icon
      }
    end
  end
  if mainMotiveAttr and _SP.SPUtil.CountTableNum(mainMotiveAttr) > 0 then
    self.WidgetBP.AttrUniFallView.UniFallView_AttrText_P:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.Handle_MainAttrData = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.AttrUniFallView.UniFallView_AttrText_P.BP_OnEntryInitialized, self, self.MotiveMainAttrDescEntryInitialized, mainMotiveAttr)
    self.WidgetBP.AttrUniFallView.UniFallView_AttrText_P:BP_SetListItems(_SP.SPUtil.CountTableNum(mainMotiveAttr))
  end
  if otherMotiveAttr and _SP.SPUtil.CountTableNum(otherMotiveAttr) > 0 then
    self.WidgetBP.AttrUniFallView.UniFallView_AttrText_S:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.Handle_OtherAttrData = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.AttrUniFallView.UniFallView_AttrText_S.BP_OnEntryInitialized, self, self.MotiveOtherAttrDescEntryInitialized, otherMotiveAttr)
    self.WidgetBP.AttrUniFallView.UniFallView_AttrText_S:BP_SetListItems(_SP.SPUtil.CountTableNum(otherMotiveAttr))
  end
  self:SetWidgetLuaBindingLocalizedText("MotiveId_Text_Target_Text", 1010900037, _SP.LocalizeUtil.LocalizeMark(0), identityPath and identityPath.Name or "")
  self:SetWidgetLuaBindingLocalizedText("MotiveEffect_Text_EffectName_Text", 1010700079, nil, motiveData.Refine)
  local motiveEffectDesc, motiveEffectParams = PlayerDetailDataModule:GetMotiveEffectDescByTableID(motiveData.EffectID)
  if -1 ~= motiveEffectDesc then
    self:SetWidgetLuaBindingLocalizedText("MotiveEffect_Text_EffectDesc_Text", motiveEffectDesc, nil, table.unpack(motiveEffectParams))
  else
    _SP.Logger.LogCfgError("C_MotiveEffectTable", motiveData.EffectID, nil, "c_asePopup_Weapon:OnShowMotiveInfo : Motive effect not found, MotiveID=%s", tostring(motiveData.ID))
  end
end

function c_asePopup_Weapon:MotiveMainAttrDescEntryInitialized(delegateID, index, widget, motiveAttr)
  index = index + 1
  widget.Text_Attribute:SetText(motiveAttr[index].Name)
  widget.Text_AttributeValue:SetText(motiveAttr[index].Value)
  if motiveAttr[index].IconPath then
    self.IconLoader:LoadIcon(motiveAttr[index].IconPath, self, self.OnLoadIcon, widget.Icon_Attribute)
  end
end

function c_asePopup_Weapon:MotiveOtherAttrDescEntryInitialized(delegateID, index, widget, motiveAttr)
  index = index + 1
  widget.Text_Attribute:SetText(motiveAttr[index].Name)
  widget.Text_AttributeValue:SetText(motiveAttr[index].Value)
  if motiveAttr[index].IconPath then
    self.IconLoader:LoadIcon(motiveAttr[index].IconPath, self, self.OnLoadIcon, widget.Icon_Attribute)
  end
end

return c_asePopup_Weapon
