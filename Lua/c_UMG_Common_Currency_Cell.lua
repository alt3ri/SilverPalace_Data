local c_UMG_Common_Currency_Cell = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_Common_Currency_Cell:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Add_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:InitView()
  self.Delegate_Btn_ClickArea_ButtonClickedEvent = _SP.DeclarationUtil.LuaDelegate()
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.ItemID = nil
  self.StaminaType = nil
  self.bNeedThousandSep = false
  self.CurStaminaCount = -1
  self.MaxStaminaCount = -1
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.StaminaExchangeModule = self:GetOtherSubModule("StaminaExchange")
  if self.WidgetBP.TextColor then
    self.TextColorList = self.WidgetBP.TextColor:ToTable()
  end
end

function c_UMG_Common_Currency_Cell:OnUnInitialize()
  self.bNeedThousandSep = false
  self:UnRegisterAllHandle()
  self.IconLoader:UnInitializeIconLoader()
end

function c_UMG_Common_Currency_Cell:SetItemID(ItemID, bShowAddButton, bNeedThousandSep)
  self.ItemID = ItemID
  bShowAddButton = bShowAddButton or false
  bNeedThousandSep = bNeedThousandSep or false
  if bShowAddButton then
    self:SetWidgetLuaBindingValue("Btn_Add_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Btn_Add_Visibility", UE.ESlateVisibility.Collapsed)
  end
  if self.StaminaExchangeModule then
    self.StaminaType = self.StaminaExchangeModule:GetStaminaTypeByItemID(ItemID, true)
  end
  self.bNeedThousandSep = bNeedThousandSep
  self:UnRegisterAllHandle()
  if self.StaminaType then
    self:InitStaminaInfo(bShowAddButton)
  else
    self:InitItemInfo()
  end
  return self.StaminaType ~= nil
end

function c_UMG_Common_Currency_Cell:InitView()
end

function c_UMG_Common_Currency_Cell:BindClickEvent_Btn_ClickArea(LuaObject, Callback, ...)
  self.Delegate_Btn_ClickArea_ButtonClickedEvent:Bind(LuaObject, Callback, ...)
end

function c_UMG_Common_Currency_Cell:InitStaminaInfo(bShowAddButton)
  if not self.StaminaExchangeModule then
    _SP.Logger.LogWarn("c_UMG_Common_Currency_Cell : InitStaminaInfo StaminaExchangeModule is nil")
    return
  end
  local Icon = self.StaminaExchangeModule:GetStaminaIcon(self.StaminaType)
  self.StaminaProxy = self.StaminaExchangeModule:GetStaminaProxy(self.StaminaType, true)
  if Icon then
    self.IconLoader:LoadIcon(Icon, self, self.OnLoadedIcon)
  end
  if self.StaminaProxy then
    self.OnStaminaChangedHandle = self.StaminaProxy:RegisterChangedDelegate(self, self.UpdateStaminaText)
  end
  if bShowAddButton then
    self.Delegate_Btn_ClickArea_ButtonClickedEvent:Bind(self, self.ShowStaminaAddPopup)
  end
  self.CurStaminaCount = -1
  self.MaxStaminaCount = -1
  self:UpdateStaminaText()
  self:UpdateTextColor()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_Common_Currency_Cell:UpdateStaminaText()
  if not self.StaminaExchangeModule then
    return
  end
  local CurCount = math.floor(self.StaminaExchangeModule:GetStaminaCurrentCount(self.StaminaType))
  local MaxCount = math.floor(self.StaminaExchangeModule:GetStaminaRecoverCapacity(self.StaminaType))
  if CurCount == self.CurStaminaCount and MaxCount == self.MaxStaminaCount then
    return
  end
  self.CurStaminaCount = CurCount
  self.MaxStaminaCount = MaxCount
  self.WidgetBP:WBPSetText(string.format("%d/%d", CurCount, MaxCount))
end

function c_UMG_Common_Currency_Cell:ShowStaminaAddPopup()
  if not self.StaminaType then
    return
  end
  _SP.SystemFunctionController:SwitchGroupByUserOperation("CommonStamina", {
    StaminaType = self.StaminaType
  }, "StaminaExchangeUI")
end

function c_UMG_Common_Currency_Cell:OnCoreTick(DeltaTime)
  if self.StaminaType then
    self:UpdateStaminaText()
  end
end

function c_UMG_Common_Currency_Cell:InitItemInfo()
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_Common_Currency_Cell : InitItemInfo PlayerDetailDataModule is nil")
    return
  end
  local ItemInfo = self:GetOtherSubModule("ItemTableReader"):GetItemInfoById(self.ItemID)
  if ItemInfo then
    local Count = self.PlayerDetailDataModule:GetItemCount(self.ItemID)
    local FormattedCount = self:GetFormattedCount(Count)
    self.WidgetBP:WBPSetText(FormattedCount)
    self.IconLoader:LoadIcon(ItemInfo.Icon, self, self.OnLoadedIcon)
    self:UpdateTextColor(Count)
  end
  self.OnItemDataChangedHandle = self.PlayerDetailDataModule:RegisterOnBagItemChanged(self, self.OnItemDataChanged)
end

function c_UMG_Common_Currency_Cell:OnItemDataChanged(ItemDataList)
  local bChange = false
  for _, ItemData in pairs(ItemDataList) do
    if ItemData.ItemID == self.ItemID then
      bChange = true
    end
  end
  if not bChange then
    return
  end
  local ItemNum = self.PlayerDetailDataModule:GetItemCount(self.ItemID)
  local FormattedCount = self:GetFormattedCount(ItemNum)
  self.WidgetBP:WBPSetText(FormattedCount)
  self:UpdateTextColor(ItemNum)
end

function c_UMG_Common_Currency_Cell:UnRegisterAllHandle()
  if self.OnItemDataChangedHandle then
    self.PlayerDetailDataModule:UnRegisterOnBagItemChanged(self.OnItemDataChangedHandle)
    self.OnItemDataChangedHandle = nil
  end
  if self.OnStaminaChangedHandle then
    self.StaminaProxy:UnRegisterChangedDelegate(self.OnStaminaChangedHandle)
    self.OnStaminaChangedHandle = nil
  end
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  self.Delegate_Btn_ClickArea_ButtonClickedEvent:UnBind()
end

function c_UMG_Common_Currency_Cell:OnLoadedIcon(Texture)
  if not Texture then
    return
  end
  self.WidgetBP:WBPSetIcon(Texture)
end

function c_UMG_Common_Currency_Cell:UpdateTextColor(Count)
  if not self.TextColorList or not self.WidgetBP.Text_Num then
    return
  end
  if nil == Count then
    local WhiteColor = self.TextColorList[1]
    self.WidgetBP.Text_Num:SetColorAndOpacity(WhiteColor)
    return
  end
  if Count >= 0 then
    local WhiteColor = self.TextColorList[1]
    self.WidgetBP.Text_Num:SetColorAndOpacity(WhiteColor)
  else
    local RedColor = self.TextColorList[2]
    self.WidgetBP.Text_Num:SetColorAndOpacity(RedColor)
  end
end

function c_UMG_Common_Currency_Cell:GetFormattedCount(Count)
  if self.bNeedThousandSep then
    local HouseModule = self:GetOtherSubModule("House")
    if HouseModule then
      Count = Count and tonumber(Count)
      Count = Count and HouseModule:FormatNumber(Count)
    end
  end
  return Count
end

function c_UMG_Common_Currency_Cell:BindEvent_Btn_ClickArea_OnClicked()
  self.Delegate_Btn_ClickArea_ButtonClickedEvent:ExecuteIfBind()
end

function c_UMG_Common_Currency_Cell:BindEvent_Btn_Add_ButtonClickedEvent()
end

return c_UMG_Common_Currency_Cell
