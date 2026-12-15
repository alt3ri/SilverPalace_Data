local c_UMG_BuffShopUI_Settlement = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BuffShopUI_Settlement:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SettleSecendTypeVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SettleFirstTypeTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SettleSecondTypeTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SettleNiagaraVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SettleTitle = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.BindBuffListA = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView1.BP_OnEntryInitialized, self, self.RefreshBuffListA)
  self.BindBuffListAReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView1.BP_OnEntryReleased, self, self.ReleasedBuffListA)
  self.BindBuffListB = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView2.BP_OnEntryInitialized, self, self.RefreshBuffListB)
  self.BindBuffListBReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView2.BP_OnEntryReleased, self, self.ReleasedBuffListB)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.OutsideShopUISys = self:GetSubModuleSystem("OutsideShopUI")
  self.BuffListInfo = {}
  self.FallViewAGroupId = 0
  self.FallViewBGroupId = 0
end

function c_UMG_BuffShopUI_Settlement:OnCoreTick(DeltaTime)
  self.AnimInTimer:TickEvent(DeltaTime)
end

function c_UMG_BuffShopUI_Settlement:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppDelegate(self.BindBuffListA)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.BindBuffListAReleased)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.BindBuffListB)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.BindBuffListBReleased)
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_BuffShopUI_Settlement:OnShow()
  self.WidgetBP.BG_Decorate:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Panel_Bg:SetVisibility(UE.ESlateVisibility.Collapsed)
  if self.ParentSubModule.bShowBackground == true then
    local TheFirstHalfTime = self.WidgetBP.Anim_Common_In_Time + self.WidgetBP.Anim_Stop_Time
    self.AnimInTimer = _SP.DeclarationUtil.LuaTimerEvent()
    self.AnimInTimer:Bind(self, self.EndAnimInEvent)
    self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
    self.AnimInTimer:Start(false, TheFirstHalfTime)
    self.WidgetBP.BG_Decorate:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Panel_Bg:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  local BuffGoodsList = self.ParentSubModule:GetBuyGoodsList() or {}
  self:Init(BuffGoodsList)
  self:SetWidgetLuaBindingLocalizedText("SettleTitle", 1010700076)
  self:SetWidgetLuaBindingValue("SettleNiagaraVisi", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_BuffShopUI_Settlement:EndAnimInEvent()
  self.ParentSubModule:SetSystemExit()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  if self.AnimInTimer then
    self.AnimInTimer = nil
  end
end

function c_UMG_BuffShopUI_Settlement:GetShopGoodsBuffIDList(GoodsID)
  local ShopGoodData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ShopBuffTable, GoodsID)
  if ShopGoodData then
    local ItemData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, ShopGoodData.ItemID)
    if ItemData then
      local BuffData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemEffectTable, tonumber(ItemData.Param[1]))
      if BuffData then
        return BuffData.BuffList
      end
    end
  end
  return nil
end

function c_UMG_BuffShopUI_Settlement:Init(GoodsList)
  local C_BuyBuffGroupUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BuyBuffGroupUITable)
  self.BuffListInfo = {}
  for _, GoodsInfo in pairs(GoodsList) do
    local BuffIDList = self:GetShopGoodsBuffIDList(GoodsInfo.ID)
    if BuffIDList then
      for _, BuffID in pairs(BuffIDList) do
        local BuyBuffInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BuyBuffUITable, BuffID)
        if not BuyBuffInfo then
          _SP.Logger.LogWarn(string.format("c_UMG_BuffShopUI_Settlement:Init  Get C_BuyBuffUITable  Data Failed  BuffId:%d", BuffID))
        end
        if BuyBuffInfo then
          local ShoppingCartBuffInfo = {}
          ShoppingCartBuffInfo.Priority = BuyBuffInfo.Priority
          ShoppingCartBuffInfo.SimpleDescID = BuyBuffInfo.SimpleDescID
          ShoppingCartBuffInfo.SimpleDescParams = BuyBuffInfo.SimpleDescParams
          ShoppingCartBuffInfo.IconPath = self.OutsideShopUISys:GetBuffIconPathByOutsideBuffId(BuffID)
          if not self.BuffListInfo[BuyBuffInfo.GroupID] then
            self.BuffListInfo[BuyBuffInfo.GroupID] = {}
          end
          table.insert(self.BuffListInfo[BuyBuffInfo.GroupID], ShoppingCartBuffInfo)
        end
      end
    else
      _SP.Logger.LogWarn("c_UMG_BuffShopUI_Settlement:Init Data Failed GoodsId:%d", GoodsInfo.ID)
    end
  end
  local ListTypeIndex = 0
  for GroupId, v in pairs(C_BuyBuffGroupUITable) do
    if self.BuffListInfo[GroupId] then
      ListTypeIndex = ListTypeIndex + 1
      _SP.SPUtil.SortByField(self.BuffListInfo[GroupId], "Priority", true)
      local CurFallViewName = ""
      if 1 == ListTypeIndex then
        local TypeTitle = _SP.MultiLanguageManager:GetLanguageTransData(v.GroupDescID) or ""
        self:SetWidgetLuaBindingValue("SettleFirstTypeTitle", TypeTitle)
        CurFallViewName = "UniFallView1"
        self.FallViewAGroupId = GroupId
      elseif 2 == ListTypeIndex then
        local TypeTitle = _SP.MultiLanguageManager:GetLanguageTransData(v.GroupDescID) or ""
        self:SetWidgetLuaBindingValue("SettleSecondTypeTitle", TypeTitle)
        CurFallViewName = "UniFallView2"
        self.FallViewBGroupId = GroupId
      end
      local CurBufListLen = _SP.SPUtil.CountTableNum(self.BuffListInfo[GroupId])
      self.WidgetBP[CurFallViewName]:BP_SetListItems(CurBufListLen)
    end
  end
  if ListTypeIndex < 2 then
    self:SetWidgetLuaBindingValue("SettleSecendTypeVisi", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("SettleSecendTypeVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_BuffShopUI_Settlement:RefreshBuffListA(delegateID, itemIndex, ItemListChild)
  self:RefreshBuffList(self.FallViewAGroupId, itemIndex, ItemListChild, self.WidgetBP.UniFallView1)
end

function c_UMG_BuffShopUI_Settlement:ReleasedBuffListA(delegateID, itemIndex, ItemListChild)
end

function c_UMG_BuffShopUI_Settlement:RefreshBuffListB(delegateID, itemIndex, ItemListChild)
  self:RefreshBuffList(self.FallViewBGroupId, itemIndex, ItemListChild, self.WidgetBP.UniFallView2)
end

function c_UMG_BuffShopUI_Settlement:ReleasedBuffListB(delegateID, itemIndex, ItemListChild)
end

function c_UMG_BuffShopUI_Settlement:RefreshBuffList(FallViewGroupId, itemIndex, ItemListChild, ListWidget)
  if not FallViewGroupId or FallViewGroupId <= 0 then
    return
  end
  local BuffIDInfoTab = self.BuffListInfo[FallViewGroupId]
  if not BuffIDInfoTab then
    return
  end
  local IndexNum = itemIndex + 1
  local BuffInfo = BuffIDInfoTab[IndexNum]
  if BuffInfo then
    local DescStr = self.OutsideShopUISys:FormatBuffDescription(BuffInfo.SimpleDescID, BuffInfo.SimpleDescParams)
    ItemListChild.SPRichText:SetText(DescStr)
    local BuffIconPath = BuffInfo.IconPath
    if BuffIconPath then
      self.IconLoader:LoadIcon(BuffIconPath, self, self.OnListLoadIcon, ListWidget, IndexNum, "Icon")
    end
  end
end

function c_UMG_BuffShopUI_Settlement:OnClickBackKey()
  self.ParentSubModule:SetSystemExit()
end

function c_UMG_BuffShopUI_Settlement:OnHidden()
  if self.AnimInTimer then
    self.AnimInTimer = nil
  end
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  self:SetWidgetLuaBindingValue("SettleNiagaraVisi", UE.ESlateVisibility.Collapsed)
end

function c_UMG_BuffShopUI_Settlement:OnShowPlatformCallFunc()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_BuffShopUI_Settlement:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function c_UMG_BuffShopUI_Settlement:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
end

function c_UMG_BuffShopUI_Settlement:OnOperationLoaded(Controller)
  self.OperationController = Controller
  local OverlaySlot = self.WidgetBP.Overlay_Operation:AddChild(Controller.WidgetBP)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  local OperationListKeyboard = {}
  local OperationListGamepad = {
    {DescID = 1000012122}
  }
  Controller:SetOperationOnKeyboard(OperationListKeyboard)
  Controller:SetOperationOnGamepad(OperationListGamepad)
end

function c_UMG_BuffShopUI_Settlement:OnHidePlatformCallFunc()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

function c_UMG_BuffShopUI_Settlement:Common_In_OnAnimationEnd()
  self.ParentSubModule:CallActiveFinish()
end

function c_UMG_BuffShopUI_Settlement:Common_Out_OnAnimationEnd()
  self.ParentSubModule:CallDeactiveFinish()
end

return c_UMG_BuffShopUI_Settlement
