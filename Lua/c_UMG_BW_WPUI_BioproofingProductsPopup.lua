local c_UMG_BW_WPUI_BioproofingProductsPopup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_WPUI_BioproofingProductsPopup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    PopUp_Content = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PopUp_Title = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PopUp_BtnCancel = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PopUp_BtnConfirm = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PopUp_BtnConfirm_EnableVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PopUp_BtnConfirm_DisEnableVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PopUp_BtnConfirm_Enable = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
  self.SysShopUI = self:GetSubModuleSystem("BionicsShopSys")
  self:SetWidgetLuaBindingLocalizedText("PopUp_Title", 1910000102)
  self:SetWidgetLuaBindingLocalizedText("PopUp_Content", 1910000103)
  self:SetWidgetLuaBindingLocalizedText("PopUp_BtnCancel", 1010700006)
  self:SetWidgetLuaBindingLocalizedText("PopUp_BtnConfirm", 1010700007)
  self.Bind_CurItemList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_PopupIcon.BP_OnEntryInitialized, self, self.RefreshSelectedItemsList)
  self.Bind_CurItemListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_PopupIcon.BP_OnEntryReleased, self, self.ReleasedSelectedItemsList)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_BW_WPUI_BioproofingProductsPopup:OnUnInitialize()
  if self.Bind_CurItemList then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_CurItemList)
    self.Bind_CurItemList = nil
  end
  if self.Bind_CurItemListReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_CurItemListReleased)
    self.Bind_CurItemListReleased = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_BW_WPUI_BioproofingProductsPopup:OnShow()
  self.BindTab_ItemListChild = {}
  self.CurItemIndex = 0
  self:RefreshListCount()
end

function c_UMG_BW_WPUI_BioproofingProductsPopup:OnHidden()
  for k, v in pairs(self.BindTab_ItemListChild) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
end

function c_UMG_BW_WPUI_BioproofingProductsPopup:RefreshListCount()
  self.CreatureList = self.WantedPosterCreatureSM:GetCreatureList()
  local CreatureListLen = #self.CreatureList
  self.WidgetBP.List_PopupIcon:BP_SetListItems(CreatureListLen)
end

function c_UMG_BW_WPUI_BioproofingProductsPopup:RefreshSelectedItemsList(delegateID, itemIndex, ItemListChild)
  if not self.CreatureList then
    return
  end
  local IndexNum = itemIndex + 1
  local CreatureId = self.CreatureList[IndexNum]
  if CreatureId then
    local C_SilverCreatureUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SilverCreatureUITable)
    if C_SilverCreatureUITable then
      local C_SilverCreatureUITableInfo = C_SilverCreatureUITable[CreatureId]
      if C_SilverCreatureUITableInfo then
        if C_SilverCreatureUITableInfo.IconPath ~= "" then
          self.IconLoader:LoadIcon(C_SilverCreatureUITableInfo.IconPath, self, self.OnListLoadIcon, self.WidgetBP.List_PopupIcon, IndexNum, "img_icon")
        end
      else
        _SP.Logger.LogWarn(string.format("c_UMG_BW_WPUI_BioproofingProductsPopup:RefreshSelectedItemsList  can not find C_SilverCreatureUITableInfo  By CreatureId:%d", CreatureId))
      end
    else
      _SP.Logger.LogWarn(string.format("c_UMG_BW_WPUI_BioproofingProductsPopup:RefreshSelectedItemsList  Get C_SilverCreatureUITable Failed"))
    end
  else
    _SP.Logger.LogWarn(string.format("c_UMG_BW_WPUI_BioproofingProductsPopup:RefreshSelectedItemsList  can not find self.CreatureList  CreatureId  By IndexNum:%d", IndexNum))
  end
  if self.BindTab_ItemListChild[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_ItemListChild[IndexNum])
  end
  self.BindTab_ItemListChild[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Btn_Bionic.OnClicked, self, function()
    self:OnClickItem(itemIndex, CreatureId)
  end)
  if self.CurItemIndex == itemIndex then
    ItemListChild.Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    ItemListChild.Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_BW_WPUI_BioproofingProductsPopup:ReleasedSelectedItemsList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex + 1
  if self.BindTab_ItemListChild[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_ItemListChild[IndexNum])
    self.BindTab_ItemListChild[IndexNum] = nil
  end
end

function c_UMG_BW_WPUI_BioproofingProductsPopup:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
end

function c_UMG_BW_WPUI_BioproofingProductsPopup:OnClickItem(itemIndex, CreatureId)
  _SP.Logger.Log("c_UMG_BW_WPUI_BioproofingProductsPopup:OnClickItem")
  self:SetChoseByItemIndex(itemIndex)
  self.CurItemIndex = itemIndex
  self.ReplacedCommodityId = CreatureId
end

function c_UMG_BW_WPUI_BioproofingProductsPopup:SetChoseByItemIndex(itemIndex)
  if itemIndex == self.CurItemIndex then
    return
  end
  local PreChildWidget = self.WidgetBP.List_PopupIcon:GetEntryWidgetFromItem(self.CurItemIndex)
  if PreChildWidget then
    PreChildWidget.Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local CurChildWidget = self.WidgetBP.List_PopupIcon:GetEntryWidgetFromItem(itemIndex)
  if CurChildWidget then
    CurChildWidget.Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_BW_WPUI_BioproofingProductsPopup:Close_Btn_OnButtonClicked()
  self.ParentSubModule:SetPopUpShow(false)
end

function c_UMG_BW_WPUI_BioproofingProductsPopup:Button_OnButtonClicked()
  self.SysShopUI:ReqBuyCommodityReplace(self.ReplacedCommodityId)
  self.ParentSubModule:SetPopUpShow(false)
end

return c_UMG_BW_WPUI_BioproofingProductsPopup
