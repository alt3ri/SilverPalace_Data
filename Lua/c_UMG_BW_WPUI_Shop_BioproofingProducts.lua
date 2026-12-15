local c_UMG_BW_WPUI_Shop_BioproofingProducts = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_WPUI_Shop_BioproofingProducts:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Top_Txt_ShopName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Top_Txt_ViewDetails = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Top_ViewDetails_Btn_HoverVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_CurItemName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_LvInfo = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_CurItemDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_CurSeleListTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Btn_Tips_Cost = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Btn_Confirm = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ImgCostVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Swit_Txt_Btn_Confirm = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Confirm_Enabled = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
  self:SetWidgetLuaBindingLocalizedText("Top_Txt_ShopName", 1910000098)
  self:SetWidgetLuaBindingLocalizedText("Top_Txt_ViewDetails", 1910000088)
  self:SetWidgetLuaBindingLocalizedText("Txt_CurSeleListTitle", 1910000099)
  self:SetWidgetLuaBindingLocalizedText("Txt_Btn_Confirm", 1910000100)
  self.WantedPosterCreatureSM = self:GetOtherSubModule("WantedPosterCreature")
  self.Bind_CurCreatureListUpdate = self.WantedPosterCreatureSM:RegisterWPCreatureListUpdate(self, self.RefreshSelectedItemsListCount)
  self.SysShopUI = self:GetSubModuleSystem("BionicsShopSys")
  self.SellOutTextStr = _SP.MultiLanguageManager:GetLanguageTransData(1010700016)
  self.Bind_ItemList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Items.BP_OnEntryInitialized, self, self.RefreshItemList)
  self.Bind_ItemListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Items.BP_OnEntryReleased, self, self.ReleasedItemList)
  self.Bind_List_Tags = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Tags.BP_OnEntryInitialized, self, self.RefreshTagList)
  self.Bind_List_TagsReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Tags.BP_OnEntryReleased, self, self.ReleasedTagList)
  self.Bind_CurItemList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_CurItem.BP_OnEntryInitialized, self, self.RefreshSelectedItemsList)
  self.Bind_CurItemListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_CurItem.BP_OnEntryReleased, self, self.ReleasedSelectedItemsList)
  self.Bind_ItemListFinished = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.List_Items.BP_OnListInitFinished, self, self.RefreshItemListFinished)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.ItemWidgetIndexTabForOnShow = {}
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:OnUnInitialize()
  if self.Bind_ItemList then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_ItemList)
    self.Bind_ItemList = nil
  end
  if self.Bind_ItemListReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_ItemListReleased)
    self.Bind_ItemListReleased = nil
  end
  if self.Bind_List_Tags then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_List_Tags)
    self.Bind_List_Tags = nil
  end
  if self.Bind_List_TagsReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_List_TagsReleased)
    self.Bind_List_TagsReleased = nil
  end
  if self.Bind_CurItemList then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_CurItemList)
    self.Bind_CurItemList = nil
  end
  if self.Bind_CurItemListReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_CurItemListReleased)
    self.Bind_CurItemListReleased = nil
  end
  if self.Bind_ItemListFinished then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.Bind_ItemListFinished)
    self.Bind_ItemListFinished = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.Bind_CurCreatureListUpdate then
    self.WantedPosterCreatureSM:UnregisterWPCreatureListUpdate(self.Bind_CurCreatureListUpdate)
  end
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:OnShow()
  self.HyperLinkHandle = _SP.DelegateEntry:RegisterCPPDelegate_String(self.WidgetBP.R_Txt_Desc.OnHyperLinkClicked, self, self.OnLinkStart)
  self.bPlayAnimCommonInBegin = false
  self.popup = self:GetOtherSubModule("Popup")
  if self.popup then
    self.popup:OnCreateCurrencyWidget(self.WidgetName)
    self.bindCurrencyCreateHandle = self.popup:RegisterOnCurrencyCreateFinished(self, self.InitCoin)
  else
    _SP.Logger.LogError("c_UMG_BW_WPUI_Shop_Relic:OnShow popup is nil")
  end
  self.CurItemListChildIndex = -1
  self.CurItemListChildId = -1
  self.BindTab_ItemListChild = {}
  self.BindTab_ItemListChildOnHover = {}
  self.BindTab_ItemListChildOnUnHover = {}
  self.Btn_Confirm_Enabled = true
  self:OnShowPlatformCallFunc()
  local CostTypePath = self.SysShopUI:GetShopCostItemIconPath()
  self.IconLoader:LoadIcon(CostTypePath, self, self.OnLoadIcon, self.WidgetBP.IconCost)
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:OnHidden()
  if self.HyperLinkHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.HyperLinkHandle)
  end
  for k, v in pairs(self.BindTab_ItemListChild) do
    _SP.UIUtil.UnbindButtonClickWithTolerance(v)
  end
  self.BindTab_ItemListChild = {}
  for k, v in pairs(self.BindTab_ItemListChildOnHover) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.BindTab_ItemListChildOnHover = {}
  for k, v in pairs(self.BindTab_ItemListChildOnUnHover) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.BindTab_ItemListChildOnUnHover = {}
  self.WidgetBP:StopAllAnimations()
  self.ItemWidgetIndexTabForOnShow = {}
  self.bPlayAnimCommonInBegin = false
  self:UnInitCoin()
  self:OnHidePlatformCallFunc()
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:OnLinkStart(DelegateID, HyperLinkContent)
  local ItemListData = self.SysShopUI:GetShopItemListData()
  local ChildInfo = ItemListData[self.CurItemListChildId]
  if not ChildInfo then
    _SP.Logger.LogWarn(string.format("c_UMG_BW_WPUI_Shop_BioproofingProducts:OnLinkStart  can not find ChildInfo   self.CurItemListChildId:%d", self.CurItemListChildId))
    return
  end
  if not ChildInfo.HyperLinkTbl then
    return
  end
  local Temp = {}
  for k, Id in pairs(ChildInfo.HyperLinkTbl) do
    local Info = {ID = Id}
    Temp[#Temp + 1] = Info
  end
  _SP.SystemFunctionController:SwitchDependentGroup("AnnotationPopup", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenAnnotation", Temp, false)
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:InitItemInfo()
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:RefreshItemListCount(IsFirst)
  local ItemListData = self.SysShopUI:GetShopItemListDataSort()
  local ItemsLen = _SP.SPUtil.CountTableNum(ItemListData)
  self.WidgetBP.List_Items:BP_SetListItems(ItemsLen)
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:RefreshItemList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex + 1
  local ItemListDataSort = self.SysShopUI:GetShopItemListDataSort()
  local ItemListData = self.SysShopUI:GetShopItemListData()
  local ItemId = ItemListDataSort[IndexNum] or 0
  local ChildInfo = ItemListData[ItemId]
  if not self.bPlayAnimCommonInBegin then
    local NumItemsPerLine = self.WidgetBP.List_Items:GetNumItemsPerLine()
    local TabIndex = math.floor(itemIndex / NumItemsPerLine) + itemIndex % NumItemsPerLine + 1
    if not self.ItemWidgetIndexTabForOnShow[TabIndex] then
      self.ItemWidgetIndexTabForOnShow[TabIndex] = {}
    end
    table.insert(self.ItemWidgetIndexTabForOnShow[TabIndex], ItemListChild)
    ItemListChild:SetVisibility(UE.ESlateVisibility.Hidden)
  end
  ItemListChild.Img_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  ItemListChild.Img_Hover:SetRenderOpacity(0)
  local CostTypePath = self.SysShopUI:GetShopCostItemIconPath()
  local ChildName = ""
  local IsSellOut = false
  if nil ~= ChildInfo then
    ChildName = ChildInfo.Name
    if ChildInfo.IsLimitCont and ChildInfo.StoreNum < 1 then
      IsSellOut = true
    end
    local QualityIconPath = self.SysShopUI:GetItemBgPathByQualityType(ChildInfo.QualityType)
    if "" ~= QualityIconPath then
      self.IconLoader:LoadIcon(QualityIconPath, self, self.OnListLoadIcon, self.WidgetBP.List_Items, IndexNum, "Img_ItemBg")
    end
    if "" ~= ChildInfo.IconPath then
      self.IconLoader:LoadIcon(ChildInfo.IconPath, self, self.OnListLoadIcon, self.WidgetBP.List_Items, IndexNum, "Img_ItemIcon")
    end
    local CoinsNumStr = tostring(ChildInfo.Cost_Money)
    ItemListChild.Txt_ItemNum:SetText(CoinsNumStr)
    local LinearColor
    local SlateColor = UE.FSlateColor()
    local MyCoinNum = self.SysShopUI:GetCurrencyCount()
    if MyCoinNum < ChildInfo.Cost_Money then
      LinearColor = ItemListChild.ItemNumColor1
    else
      LinearColor = ItemListChild.ItemNumColor2
    end
    if LinearColor then
      SlateColor.SpecifiedColor = LinearColor
      ItemListChild.Txt_ItemNum:SetColorAndOpacity(SlateColor)
    else
      _SP.Logger.LogWarn("c_UMG_BW_WPUI_Shop_BioproofingProducts:RefreshItemList  can not find UMG Var ItemNumColor Value")
    end
  end
  if "" ~= CostTypePath then
    self.IconLoader:LoadIcon(CostTypePath, self, self.OnListLoadIcon, self.WidgetBP.List_Items, IndexNum, "IconCost")
  end
  ItemListChild.Txt_ProductName:SetText(ChildName)
  if not IsSellOut then
    ItemListChild.CanvasPanel_Mask:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    ItemListChild.Txt_SellOut:SetText(self.SellOutTextStr)
    ItemListChild.CanvasPanel_Mask:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if self.BindTab_ItemListChild[IndexNum] then
    _SP.UIUtil.UnbindButtonClickWithTolerance(self.BindTab_ItemListChild[IndexNum])
  end
  if self.BindTab_ItemListChildOnHover[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindTab_ItemListChildOnHover[IndexNum])
  end
  if self.BindTab_ItemListChildOnUnHover[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindTab_ItemListChildOnUnHover[IndexNum])
  end
  _SP.Logger.Log("c_UMG_BW_WPUI_Shop_BioproofingProducts:Bind Item->ClickWithTolerance  ")
  self.BindTab_ItemListChild[IndexNum] = _SP.UIUtil.BindButtonClickWithTolerance(ItemListChild.Btn_Click, self, function()
    _SP.Logger.Log("c_UMG_BW_WPUI_Shop_BioproofingProducts:OnClicked_ItemListChild")
    self:OnClickItem(IndexNum, ItemId)
  end, nil, self.WidgetBP.List_Items)
  self.BindTab_ItemListChildOnHover[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Btn_Click.OnHovered, self, function()
    self:OnHoverItem(IndexNum)
  end)
  self.BindTab_ItemListChildOnUnHover[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Btn_Click.OnUnHovered, self, function()
    self:OnUnHoverItem(IndexNum)
  end)
  if self.CurItemListChildIndex < 0 then
    self.CurItemListChildIndex = IndexNum
    self.CurItemListChildId = ItemId
  end
  if self.CurItemListChildId == ItemId then
    self.CurItemListChildIndex = IndexNum
    ItemListChild.SelectPanel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    ItemListChild.Img_Select:SetRenderOpacity(1)
    self:UpdateItemDetailInfo()
  else
    ItemListChild.SelectPanel:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:ReleasedItemList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex + 1
  if self.BindTab_ItemListChild[IndexNum] then
    _SP.UIUtil.UnbindButtonClickWithTolerance(self.BindTab_ItemListChild[IndexNum])
    self.BindTab_ItemListChild[IndexNum] = nil
  end
  if self.BindTab_ItemListChildOnHover[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindTab_ItemListChildOnHover[IndexNum])
    self.BindTab_ItemListChildOnHover[IndexNum] = nil
  end
  if self.BindTab_ItemListChildOnUnHover[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindTab_ItemListChildOnUnHover[IndexNum])
    self.BindTab_ItemListChildOnUnHover[IndexNum] = nil
  end
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:RefreshItemListFinished()
  if not self.bPlayAnimCommonInBegin then
    self.bPlayAnimCommonInBegin = true
    self.ViewModel:StartTimer_Callback(0.01, self, self.PlayAnimItemCommonIn, {1})
  end
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:PlayAnimItemCommonIn(CurIndex)
  local CurWidgetTab = self.ItemWidgetIndexTabForOnShow[CurIndex]
  local EndTime = 0
  if CurWidgetTab then
    for _, CurWidget in pairs(CurWidgetTab) do
      if CurWidget then
        CurWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        CurWidget:PlayAnimation(CurWidget.Common_In)
        if 0 == EndTime then
          EndTime = CurWidget.Common_In:GetEndTime()
        end
      end
    end
  end
  CurIndex = CurIndex + 1
  if self.ItemWidgetIndexTabForOnShow[CurIndex] then
    self.ViewModel:StartTimer_Callback(0.01, self, self.PlayAnimItemCommonIn, {CurIndex})
  else
    self.ViewModel:StartTimer_Callback(EndTime, self, self.PlayAnimItemCommonInEnd, {})
  end
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:PlayAnimItemCommonInEnd()
  self.ItemWidgetIndexTabForOnShow = {}
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:OnClickItem(ListIndex, ItemID)
  _SP.Logger.Log(string.format("c_UMG_BW_WPUI_Shop_BioproofingProducts:OnClickItem    ItemTabIndex:%d ,ItemId:%d", ListIndex, ItemID))
  if self.CurItemListChildIndex == ListIndex then
    return
  end
  if self.CurItemListChildIndex > 0 then
    local PreChildWidget = self.WidgetBP.List_Items:GetEntryWidgetFromItem(self.CurItemListChildIndex - 1)
    if PreChildWidget then
      PreChildWidget.SelectPanel:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  self.CurItemListChildIndex = ListIndex
  self.CurItemListChildId = ItemID
  self:UpdateItemSelectedInfo()
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:UpdateItemSelectedInfo()
  local ChildWidget = self.WidgetBP.List_Items:GetEntryWidgetFromItem(self.CurItemListChildIndex - 1)
  if ChildWidget then
    ChildWidget.SelectPanel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    ChildWidget:StopAllAnimations()
    ChildWidget:PlayAnimation(ChildWidget.Click)
    ChildWidget.Img_Hover:SetRenderOpacity(0)
  end
  self.WidgetBP:PlayAnimation(self.WidgetBP.Change_In)
  self:UpdateItemDetailInfo()
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:OnHoverItem(ListIndex)
  if self.CurItemListChildIndex == ListIndex or self.ItemWidgetIndexTabForOnShow[1] then
    return
  end
  local ChildWidget = self.WidgetBP.List_Items:GetEntryWidgetFromItem(ListIndex - 1)
  if ChildWidget then
    ChildWidget:StopAllAnimations()
    ChildWidget:PlayAnimation(ChildWidget.Hover)
  end
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:OnUnHoverItem(ListIndex)
  if self.CurItemListChildIndex == ListIndex or self.ItemWidgetIndexTabForOnShow[1] then
    return
  end
  local ChildWidget = self.WidgetBP.List_Items:GetEntryWidgetFromItem(ListIndex - 1)
  if ChildWidget then
    ChildWidget:StopAllAnimations()
    ChildWidget:PlayAnimationReverse(ChildWidget.Hover)
  end
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:UpdateItemDetailInfo()
  local ItemListData = self.SysShopUI:GetShopItemListData()
  local ChildInfo = ItemListData[self.CurItemListChildId]
  if not ChildInfo then
    _SP.Logger.LogWarn(string.format("c_UMG_BW_WPUI_Shop_BioproofingProducts:UpdateItemDetailInfo  can not find ChildInfo   self.CurItemListChildId:%d", self.CurItemListChildId))
    return
  end
  if ChildInfo.IconPath ~= "" then
    self.IconLoader:LoadIcon(ChildInfo.IconPath, self, self.OnLoadIcon, self.WidgetBP.UMG_Detail_Icon.img_icon)
  end
  self:UpdateItemDetailQualityBG(ChildInfo.QualityType)
  self:RefreshTagListCount(ChildInfo.TagIdArr)
  self:RefreshSelectedItemsListCount()
  self:SetWidgetLuaBindingValue("Txt_CurItemName", ChildInfo.Name)
  self:SetWidgetLuaBindingValue("Txt_LvInfo", ChildInfo.LvStr)
  self:SetWidgetLuaBindingValue("Txt_CurItemDesc", ChildInfo.DescText)
  if ChildInfo.IsLimitCont and ChildInfo.StoreNum < 1 then
    self:SetWidgetLuaBindingValue("Txt_Btn_Tips_Cost", self.SellOutTextStr)
    self:SetWidgetLuaBindingValue("ImgCostVisi", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Swit_Txt_Btn_Confirm", 1)
    self.Btn_Confirm_Enabled = false
  else
    self:SetWidgetLuaBindingValue("ImgCostVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    local MyCoinNum = self.SysShopUI:GetCurrencyCount()
    local CostStr = tostring(ChildInfo.Cost_Money)
    if MyCoinNum < ChildInfo.Cost_Money then
      local LackStr = _SP.MultiLanguageManager:GetLanguageTransData(1910000101)
      CostStr = UE.USPFunctionLibrary.FormatText_CPP(LackStr, CostStr)
      self:SetWidgetLuaBindingValue("Swit_Txt_Btn_Confirm", 1)
      self.Btn_Confirm_Enabled = false
    else
      self:SetWidgetLuaBindingValue("Swit_Txt_Btn_Confirm", 0)
      self.Btn_Confirm_Enabled = true
    end
    self:SetWidgetLuaBindingValue("Txt_Btn_Tips_Cost", CostStr)
  end
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:UpdateItemDetailQualityBG(QualityType)
  local BGColor = UE.FLinearColor()
  local ArrIndex = 1
  if QualityType == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.Blue then
    ArrIndex = 3
  elseif QualityType == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.Purple then
    ArrIndex = 2
  elseif QualityType == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.White then
    ArrIndex = 4
  elseif QualityType == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.Gold then
    ArrIndex = 1
  elseif QualityType == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.Green then
    ArrIndex = 5
  end
  BGColor = self.WidgetBP.UMG_Detail_Icon.Quality_Colour:Get(ArrIndex)
  self.WidgetBP.UMG_Detail_Icon.img_icon_bg_quality:SetColorAndOpacity(BGColor)
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:RefreshTagListCount(TagIdArr)
  local ArrLen = #TagIdArr
  self.WidgetBP.List_Tags:BP_SetListItems(ArrLen)
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:RefreshTagList(delegateID, itemIndex, ItemListChild)
  local ItemListData = self.SysShopUI:GetShopItemListData()
  local ChildInfo = ItemListData[self.CurItemListChildId]
  if not ChildInfo then
    _SP.Logger.LogWarn(string.format("c_UMG_BW_WPUI_Shop_BioproofingProducts:RefreshTagList  can not find ChildInfo   self.CurItemListChildId:%d", self.CurItemListChildId))
    return
  end
  local IndexNum = itemIndex + 1
  local TagId = ChildInfo.TagIdArr[IndexNum]
  if not TagId then
    TagId = 1010700016
    _SP.Logger.LogWarn(string.format("c_UMG_BW_WPUI_Shop_BioproofingProducts:RefreshTagList  can not find ChildInfo.TagIdArr TagId  By IndexNum:%d", IndexNum))
  end
  local TempTextStr = _SP.MultiLanguageManager:GetLanguageTransData(TagId)
  ItemListChild.Txt_Type:SetText(TempTextStr)
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:ReleasedTagList(delegateID, itemIndex, ItemListChild)
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:RefreshSelectedItemsListCount()
  local CreatureListData = self.WantedPosterCreatureSM:GetCreatureList()
  local TabIndex = 0
  self.CreatureList = {}
  self.SelectedItemsReplaceIndex = nil
  for _, v in pairs(CreatureListData) do
    TabIndex = TabIndex + 1
    self.CreatureList[TabIndex] = v.CreatureID
  end
  local CreatureMaxNum = self.WantedPosterCreatureSM:GetCreatureMaxNum()
  CreatureMaxNum = math.floor(CreatureMaxNum)
  if not self.SelectedItemsReplaceIndex and TabIndex < CreatureMaxNum then
    self.SelectedItemsReplaceIndex = TabIndex + 1
  end
  self.WidgetBP.List_CurItem:BP_SetListItems(CreatureMaxNum)
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:RefreshSelectedItemsList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex + 1
  local CreatureId = self.CreatureList[IndexNum]
  if self.SelectedItemsReplaceIndex and self.SelectedItemsReplaceIndex == IndexNum then
    ItemListChild.Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    ItemListChild.Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if not CreatureId then
    ItemListChild.img_icon:SetVisibility(UE.ESlateVisibility.Collapsed)
    ItemListChild.img_icon_bg_quality:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  else
    ItemListChild.img_icon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    ItemListChild.img_icon_bg_quality:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  local P_WantedPosterCreatureInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterCreatureTable, CreatureId)
  if not P_WantedPosterCreatureInfo then
    _SP.Logger.LogCfgError("P_WantedPosterCreatureTable", CreatureId, nil, "c_UMG_BW_WPUI_Shop_BioproofingProducts:RefreshSelectedItemsList  Get P_WantedPosterCreatureTable  ID:%d  Failed", CreatureId)
    return
  end
  local QualityType = P_WantedPosterCreatureInfo.Quality
  local BGColor = UE.FLinearColor()
  if QualityType == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.Blue then
    BGColor = ItemListChild.Quality:Get(3)
  elseif QualityType == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.Purple then
    BGColor = ItemListChild.Quality:Get(4)
  elseif QualityType == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.Gold then
    BGColor = ItemListChild.Quality:Get(5)
  elseif QualityType == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.Green then
    BGColor = ItemListChild.Quality:Get(2)
  elseif QualityType == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.White then
    BGColor = ItemListChild.Quality:Get(1)
  end
  ItemListChild.img_icon_bg_quality:SetColorAndOpacity(BGColor)
  local SilverCreatureID = P_WantedPosterCreatureInfo.SilverCreatureID
  if SilverCreatureID then
    local C_SilverCreatureUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SilverCreatureUITable)
    if C_SilverCreatureUITable then
      local C_SilverCreatureUITableInfo = C_SilverCreatureUITable[SilverCreatureID]
      if C_SilverCreatureUITableInfo then
        if C_SilverCreatureUITableInfo.IconPath ~= "" then
          self.IconLoader:LoadIcon(C_SilverCreatureUITableInfo.IconPath, self, self.OnListLoadIcon, self.WidgetBP.List_CurItem, IndexNum, "img_icon")
        end
      else
        _SP.Logger.LogWarn(string.format("c_UMG_BW_WPUI_Shop_BioproofingProducts:RefreshSelectedItemsList  can not find C_SilverCreatureUITableInfo  By SilverCreatureID:%d", SilverCreatureID))
      end
    else
      _SP.Logger.LogWarn(string.format("c_UMG_BW_WPUI_Shop_BioproofingProducts:RefreshSelectedItemsList  Get C_SilverCreatureUITable Failed"))
    end
  else
    _SP.Logger.LogWarn(string.format("c_UMG_BW_WPUI_Shop_BioproofingProducts:RefreshSelectedItemsList  can not find P_WantedPosterCreatureTab  ID  By IndexNum:%d", IndexNum))
  end
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:ReleasedSelectedItemsList(delegateID, itemIndex, ItemListChild)
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:Btn_ViewDetail_OnButtonClicked()
  _SP.Logger.Log("c_UMG_BW_WPUI_Shop_BioproofingProducts:Btn_ViewDetail_OnButtonClicked ")
  _SP.SystemFunctionController:SwitchMutexGroup("WantedPoster_ViewBuildEntry", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenViewBuild", {Page = 4}, false)
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:Btn_Close_OnButtonClicked()
  _SP.Logger.Log("c_UMG_BW_WPUI_Shop_BioproofingProducts:Btn_Close_OnButtonClicked ")
  self.SysShopUI:ExitSystem()
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:Btn_Purchase_OnButtonClicked()
  _SP.Logger.Log(string.format("c_UMG_BW_WPUI_Shop_BioproofingProducts:Btn_Purchase_OnButtonClicked   CurItemListChildId:%d", self.CurItemListChildId))
  if not self.Btn_Confirm_Enabled then
    local popup = self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem")
    if not popup then
      _SP.Logger.LogError("c_UMG_BW_WPUI_Shop_BioproofingProducts:Btn_Purchase_OnButtonClicked   popup is nil")
      return
    end
    local TipsId = 0
    if self.ViewModel.ImgCostVisi == UE.ESlateVisibility.Collapsed then
      TipsId = 1910000125
    else
      TipsId = 1910000124
    end
    popup:ShowToastWidgetByID(TipsId)
  elseif self.CurItemListChildId and self.CurItemListChildId > 0 and self.CreatureList then
    self.SysShopUI:ReqBuyCommodity(self.CurItemListChildId)
  end
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:Btn_Purchase_OnButtonHover()
  _SP.Logger.Log("c_UMG_BW_WPUI_Shop_BioproofingProducts:Btn_Purchase_OnButtonHover")
  self.WidgetBP.UMG_Btn_Confirm:PlayAnimation(self.WidgetBP.UMG_Btn_Confirm.Hover)
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:Btn_Purchase_OnButtonUnHover()
  _SP.Logger.Log("c_UMG_BW_WPUI_Shop_BioproofingProducts:Btn_Purchase_OnButtonUnHover")
  self.WidgetBP.UMG_Btn_Confirm:PlayAnimationReverse(self.WidgetBP.UMG_Btn_Confirm.Hover)
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:Btn_Purchase_OnButtonPressed()
  _SP.Logger.Log("c_UMG_BW_WPUI_Shop_BioproofingProducts:Btn_Purchase_OnButtonPressed")
  self.WidgetBP.UMG_Btn_Confirm:PlayAnimation(self.WidgetBP.UMG_Btn_Confirm.Pressed)
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:Btn_Purchase_OnButtonReleased()
  _SP.Logger.Log("c_UMG_BW_WPUI_Shop_BioproofingProducts:Btn_Purchase_OnButtonReleased")
  self.WidgetBP.UMG_Btn_Confirm:PlayAnimationReverse(self.WidgetBP.UMG_Btn_Confirm.Pressed)
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:Btn_Examine_OnButtonHovered()
  self:SetWidgetLuaBindingValue("Top_ViewDetails_Btn_HoverVisi", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:Btn_Examine_OnButtonUnhovered()
  self:SetWidgetLuaBindingValue("Top_ViewDetails_Btn_HoverVisi", UE.ESlateVisibility.Collapsed)
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:InitCoin()
  self.UMG_Common_CurrencyList = self.popup:OnGetCurrencyWidgetByTag(self.WidgetName)
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.UMG_Shop_Top.Overlay_CurrencyList, self.WidgetBP, self.ControllerID, self.UMG_Common_CurrencyList.WidgetBP, self.UMG_Common_CurrencyList.ControllerID)
  self.UMG_Common_CurrencyList.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:UpdateCoin()
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:UpdateCoin()
  local CurrencyType = _SP.DataManager.DataEnumTypeConfig.MoneyType.ThoughtSand
  if self.UMG_Common_CurrencyList then
    local CurrencyID = self.ShopDataSys:GetShopCostID()
    local Currency = {
      {
        currencyID = CurrencyID,
        isShowAdd = false,
        luaObject = self,
        Callback = self.CoinCallback
      }
    }
    self.UMG_Common_CurrencyList:OnShowListCurrencyByItemIDs(Currency)
  end
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:CoinCallback(Params)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_BW_WPUI_Shop_BioproofingProducts : Popup is nil")
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  if not PopupSystem then
    _SP.Logger.LogWarn("c_UMG_BW_WPUI_Shop_BioproofingProducts : PopupSystem is nil")
    return
  end
  local ItemListIds = {
    self.ShopDataSys:GetShopCostID()
  }
  local args = {ItemListIds = ItemListIds, CurClickIndex = 1}
  PopupSystem:OnShowPropsTips(args, "Shop_BioproofingProducts")
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:UnInitCoin()
  if self.popup and self.bindCurrencyCreateHandle then
    self.UMG_Common_CurrencyList = nil
    self.popup:UnRegisterOnCurrencyCreateFinished(self.bindCurrencyCreateHandle)
    self.bindCurrencyCreateHandle = nil
    self.popup:OnDestroyCreatedUserWidget(self.WidgetName)
  end
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:OnShowPlatformCallFunc()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:OnOperationLoaded(Controller)
  self.OperationController = Controller
  local OverlaySlot = self.WidgetBP.Overlay_Operation:AddChild(Controller.WidgetBP)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  local OperationListKeyboard = {}
  local OperationListGamepad = {
    {DescID = 1000012120},
    {DescID = 1000012121},
    {DescID = 1000012122}
  }
  Controller:SetOperationOnKeyboard(OperationListKeyboard)
  Controller:SetOperationOnGamepad(OperationListGamepad)
end

function c_UMG_BW_WPUI_Shop_BioproofingProducts:OnHidePlatformCallFunc()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

return c_UMG_BW_WPUI_Shop_BioproofingProducts
