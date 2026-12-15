local c_UMG_Common_Gem_Filter = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_Gem_Filter:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    FilterTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    FilterBtnConfirmTxt = _SP.CommonDefine.WidgetLuaBindingType.FText,
    FilterBtnCancelTxt = _SP.CommonDefine.WidgetLuaBindingType.FText,
    FilterBtnCloseVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    FilterBtnCancelVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.BtnBindTab = {}
  self.FilterListTab = {}
end

function c_UMG_Common_Gem_Filter:OnUnInitialize()
end

function c_UMG_Common_Gem_Filter:Init(args)
  self.confirmCallBack = args.confirmCallBack
  self.cancelCallBack = args.cancelCallBack
  self.closeCallBack = args.closeCallBack
  self.luaObject = args.luaObject
  self.isNotShowClose = args.isNotShowClose or false
  self.FilterListTab = args.filterListTab or {}
  if args.titleId then
    self:SetWidgetLuaBindingLocalizedText("FilterTitle", args.titleId)
  else
    self:SetWidgetLuaBindingLocalizedText("FilterTitle", 1000100014)
  end
  if self.cancelCallBack then
    self:SetWidgetLuaBindingValue("FilterBtnCancelVisi", UE.ESlateVisibility.Visible)
  else
    self:SetWidgetLuaBindingValue("FilterBtnCancelVisi", UE.ESlateVisibility.Collapsed)
  end
  if self.isNotShowClose then
    self:SetWidgetLuaBindingValue("FilterBtnCloseVisi", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("FilterBtnCloseVisi", UE.ESlateVisibility.Visible)
  end
  local FilterListTabLen = #self.FilterListTab
  self.UniViewFilterListHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Type.BP_OnEntryInitialized, self, self.OnRefreshList)
  self.WidgetBP.UniFallView_Type:BP_SetListItems(FilterListTabLen)
end

function c_UMG_Common_Gem_Filter:OnShow()
  self.BtnBindTab = {}
  self:InitTrans()
end

function c_UMG_Common_Gem_Filter:InitTrans()
  local prefixConfirm = "<RickTextImage_Input Key=\"Gamepad_Y\">"
  local prefixReset = "<RickTextImage_Input Key=\"Gamepad_X\">"
  local ConfirmContext = prefixConfirm .. _SP.MultiLanguageManager:GetLanguageTransData(1700000029)
  local ResetContext = prefixReset .. _SP.MultiLanguageManager:GetLanguageTransData(1010800021)
  self:SetWidgetLuaBindingValue("FilterBtnConfirmTxt", ConfirmContext)
  self:SetWidgetLuaBindingValue("FilterBtnCancelTxt", ResetContext)
end

function c_UMG_Common_Gem_Filter:OnHidden()
  if self.UniViewFilterListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.UniViewFilterListHandle)
    self.UniViewFilterListHandle = nil
  end
  for _, v in pairs(self.BtnBindTab) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BtnBindTab = {}
end

function c_UMG_Common_Gem_Filter:OnRefreshList(DelegateID, Index, Widget)
  Index = Index + 1
  _SP.Logger.Log("c_UMG_Common_Gem_Filter : OnRefreshList  Begin Index:" .. Index)
  local transID = self.FilterListTab[Index].Id
  Widget.SPRichTextBlock_Option:SetText(_SP.MultiLanguageManager:GetLanguageTransData(transID))
  local checkState = 1 == self.FilterListTab[Index].Val
  Widget.CheckBox_State:SetIsChecked(checkState)
  if self.BtnBindTab[Widget] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BtnBindTab[Widget])
  end
  self.BtnBindTab[Widget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Select.OnClicked, self, function()
    self:OnClicked_ItemButton(Index)
  end)
end

function c_UMG_Common_Gem_Filter:OnClicked_ItemButton(Index)
  local ItemWidget = self.WidgetBP.UniFallView_Type:GetEntryWidgetFromItem(Index - 1)
  if ItemWidget then
    local CheckState = 1 == self.FilterListTab[Index].Val
    if CheckState then
      self.FilterListTab[Index].Val = 0
    else
      self.FilterListTab[Index].Val = 1
    end
    ItemWidget.CheckBox_State:SetIsChecked(not CheckState)
    _SP.Logger.Log(string.format("c_UMG_Common_Gem_Filter : OnClicked_ItemButton  Index:%d   CheckState:%d", Index, self.FilterListTab[Index].Val))
  else
    _SP.Logger.LogWarn(string.format("c_UMG_Common_Gem_Filter:OnClicked_ItemButton  Index:%d   Widget is nil", Index))
  end
end

function c_UMG_Common_Gem_Filter:OnButtonClicked_Cancel()
  if self.cancelCallBack then
    self.cancelCallBack(self.luaObject)
  end
  local ItemsNum = self.WidgetBP.UniFallView_Type:GetListItems()
  for i = 1, ItemsNum do
    local ItemWidget = self.WidgetBP.UniFallView_Type:GetEntryWidgetFromItem(i - 1)
    if ItemWidget then
      ItemWidget.CheckBox_State:SetIsChecked(false)
    end
  end
  local FilterListTabLen = #self.FilterListTab
  for i = 1, FilterListTabLen do
    self.FilterListTab[i].Val = 0
  end
end

function c_UMG_Common_Gem_Filter:OnButtonClicked_Confirm()
  if self.confirmCallBack then
    self.confirmCallBack(self.luaObject, self.FilterListTab)
  end
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Common_Gem_Filter:OnButtonClicked_Close()
  if self.closeCallBack then
    self.closeCallBack(self.luaObject)
  end
  self.ViewModel:CloseWidget(self.WidgetName)
end

return c_UMG_Common_Gem_Filter
