local c_UMG_Collection_Tips = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local RarePath = {
  "/Game/UI/Common/Atlas/Sprites/MainModule/MainModule_BigWorld/BW_Collection/Collection_PackageTips/T_Collection_PackageTips_Flower.T_Collection_PackageTips_Flower",
  "/Game/UI/Common/Atlas/Sprites/MainModule/MainModule_BigWorld/BW_Collection/Collection_PackageTips/T_Collection_PackageTips_Flower_1.T_Collection_PackageTips_Flower_1"
}
local QualityPaths = {
  "/Game/UI/Common/Atlas/Icon/Collection/Quality/T_Collection_Quality_Bg_01.T_Collection_Quality_Bg_01",
  "/Game/UI/Common/Atlas/Icon/Collection/Quality/T_Collection_Quality_Bg_05.T_Collection_Quality_Bg_05",
  "/Game/UI/Common/Atlas/Icon/Collection/Quality/T_Collection_Quality_Bg_02.T_Collection_Quality_Bg_02",
  "/Game/UI/Common/Atlas/Icon/Collection/Quality/T_Collection_Quality_Bg_03.T_Collection_Quality_Bg_03",
  "/Game/UI/Common/Atlas/Icon/Collection/Quality/T_Collection_Quality_Bg_04.T_Collection_Quality_Bg_04"
}

function c_UMG_Collection_Tips:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Detail_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Bg_Left_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_Bg_Quality_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_Item_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MI_UIFX_Light_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    TextBlock_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_Desc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Desc_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetWidgetLuaBindingLocalizedText("TextBlock_Detail_Text", 1011702003)
  self.GetPreciousItemTipSystem = self:GetSubModuleSystem("PreciousItemGet")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not RedDotUIModule then
    _SP.Logger.LogWarn("c_UMG_Collection_Tips:OnInitialize RedDotUIModule is nil")
  else
    self.RedDotWidgetCreateSystem = RedDotUIModule:GetSubModuleSystem("RedDotWidgetCreateSystem")
    if self.RedDotWidgetCreateSystem then
      self.RedDotWidgetRegisterId = self.RedDotWidgetCreateSystem:RequestIndependentRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.New, self.WidgetBP.UMG_Common_RedDot)
    end
  end
end

function c_UMG_Collection_Tips:OnUnInitialize()
  if self.IconLoader ~= nil then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  if self.RedDotWidgetRegisterId and self.RedDotWidgetCreateSystem then
    self.RedDotWidgetCreateSystem:RequestDestroyIndependentRedDotWidget(self.RedDotWidgetRegisterId)
    self.RedDotWidgetRegisterId = nil
  end
  self.ShowInfo = nil
end

function c_UMG_Collection_Tips:OnShow()
  self:UpdateUI()
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.ParentSubModule:DisableHudSFT(self.WidgetName)
end

function c_UMG_Collection_Tips:OnHidden()
  self.ParentSubModule:ResetHudSFT(self.WidgetName)
end

function c_UMG_Collection_Tips:OnLoadData(TipInfo)
  if not TipInfo then
    _SP.Logger.LogWarn("c_UMG_Collection_Tips OnLoadData() TipInfo is nil")
    return
  end
  local ShowInfo = {}
  local ImagePath
  if TipInfo.TipType == self.ParentSubModule.SubModuleConfig.PreciousItemType.Gossip then
    local GossipID = TipInfo.id or 0
    local GossipRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GossipTable, GossipID)
    if not GossipRow then
      _SP.Logger.LogCfgError("C_GossipTable", GossipID, nil, "c_UMG_Collection_Tips:OnLoadData GossipRow not found")
      return
    end
    ShowInfo.Type = self.ParentSubModule.SubModuleConfig.PreciousItemType.Gossip
    ShowInfo.Name = GossipRow.TitleID
    ShowInfo.IsShow = true
    ShowInfo.Rare = 1
    ShowInfo.GossipID = GossipID
    ShowInfo.CompendiumID = TipInfo.CompendiumID
    ImagePath = self.ParentSubModule.SubModuleConfig.GossipDefaultIconPath
  else
    local ItemID = TipInfo.id or 0
    local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
    local ItemInfo = nil ~= ItemTableReader and ItemTableReader:GetItemUIConfig(ItemID) or _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, ItemID)
    if nil == ItemInfo then
      _SP.Logger.LogWarn("c_UMG_Collection_Tips OnLoadData() ItemInfo is nil, ItemID = " .. ItemID)
      return
    end
    ShowInfo.Type = self.ParentSubModule.SubModuleConfig.PreciousItemType.Collection
    ShowInfo.Name = ItemInfo.Name
    ShowInfo.IsShow = TipInfo.IsShow
    ShowInfo.Rare = ItemInfo.Rare or 1
    ShowInfo.ItemID = ItemID
    ImagePath = ItemInfo.Icon
  end
  self.ShowInfo = ShowInfo
  local MIColor = self.WidgetBP.MI_UIFX_LightColor[ShowInfo.Rare]
  if MIColor then
    self:SetWidgetLuaBindingValue("MI_UIFX_Light_ColorAndOpacity", MIColor)
  end
  if ImagePath then
    self.IconLoader:LoadIcon(ImagePath, self, self.OnImageLoadedFinish_CollectionTip)
  else
    _SP.Logger.LogWarn("c_UMG_Collection_Tips OnLoadData() ImagePath is nil, TipType = " .. tostring(TipInfo.TipType))
    if self.GetPreciousItemTipSystem then
      self.GetPreciousItemTipSystem:OnLoadDataFinished()
    end
  end
end

function c_UMG_Collection_Tips:OnImageLoadedFinish_CollectionTip(ImageTexture)
  if not ImageTexture then
    _SP.Logger.LogWarn("c_UMG_Collection_Tips ImageTexture is nil")
  else
    self:SetWidgetLuaBindingValue("Image_Item_SetBrushFromTexture", ImageTexture)
  end
  if self.GetPreciousItemTipSystem then
    self.GetPreciousItemTipSystem:OnLoadDataFinished()
  end
end

function c_UMG_Collection_Tips:UpdateUI()
  if not self.ShowInfo then
    return
  end
  local Info = self.ShowInfo
  self:SetWidgetLuaBindingLocalizedText("TextBlock_Name_Text", Info.Name)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_Desc_Text", 1011702001)
  self:SetWidgetLuaBindingValue("Image_Line_Visibility", Info.IsShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("TextBlock_Desc_Visibility", Info.IsShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  local QualityPath = QualityPaths[Info.Rare] or QualityPaths[1]
  self.IconLoader:LoadIcon(QualityPath, self, self.OnImageLoadedFinish_RareBg)
  local Path = 5 == Info.Rare and RarePath[2] or RarePath[1]
  self.IconLoader:LoadIcon(Path, self, self.OnImageLoadedFinish_Flower)
end

function c_UMG_Collection_Tips:OnImageLoadedFinish_Flower(ImageTexture)
  if not ImageTexture then
    _SP.Logger.LogWarn("c_UMG_Collection_Tips OnImageLoadedFinish_Flower ImageTexture is nil")
    return
  end
  self:SetWidgetLuaBindingValue("Img_Bg_Left_SetBrushFromTexture", ImageTexture)
end

function c_UMG_Collection_Tips:OnImageLoadedFinish_RareBg(ImageTexture)
  if not ImageTexture then
    _SP.Logger.LogWarn("c_UMG_Collection_Tips OnImageLoadedFinish_RareBg ImageTexture is nil")
    return
  end
  self:SetWidgetLuaBindingValue("Image_Bg_Quality_SetBrushFromTexture", ImageTexture)
end

function c_UMG_Collection_Tips:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and (UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_H or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_View) then
    self:OnInterfaceDetail()
    return true
  end
  return false
end

function c_UMG_Collection_Tips:OnInputDeviceChanged(InputDeviceType)
  if 2 == InputDeviceType then
    self:SetWidgetLuaBindingLocalizedText("InputPrompt_Txt_Key_Text", 1000001009)
  else
    self:SetWidgetLuaBindingValue("InputPrompt_Txt_Key_Text", "<img id=\"H\"/>")
  end
end

function c_UMG_Collection_Tips:OnInterfaceDetail()
  if not self.ShowInfo then
    return
  end
  if self.ShowInfo.Type == self.ParentSubModule.SubModuleConfig.PreciousItemType.Gossip then
    if not self.ShowInfo.CompendiumID then
      _SP.Logger.LogWarn("c_UMG_Collection_Tips:OnInterfaceDetail Gossip CompendiumID is nil")
      return
    end
    local ViewData = {
      TargetCompendiumType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.Gossip,
      CompendiumID = self.ShowInfo.CompendiumID
    }
    _SP.SystemFunctionController:SwitchGroupByUserOperation("CompendiumUIModule", ViewData, "CompendiumDeepLink")
    return
  end
  if self.ShowInfo.ItemID == nil then
    return
  end
  local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  local ItemType = ItemTableReader and ItemTableReader:GetItemTypeByID(self.ShowInfo.ItemID) or 0
  if ItemType ~= _SP.DataManager.DataEnumTypeConfig.ItemType.BookCollection then
    _SP.Logger.LogWarn("c_UMG_Collection_Tips:OnInterfaceDetail: ItemType is not BookCollection")
    return
  end
  local ViewData = {
    ItemID = self.ShowInfo.ItemID
  }
  _SP.SystemFunctionController:SwitchGroupByUserOperation("BookCollectionContentUI", ViewData)
end

function c_UMG_Collection_Tips:BindEvent_Button_Item_OnClicked()
  self:OnInterfaceDetail()
end

return c_UMG_Collection_Tips
