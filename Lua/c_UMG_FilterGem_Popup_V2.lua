local c_UMG_FilterGem_Popup_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_FilterGem_Popup_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Bottom_Button_Btn_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    FilterBtnCancelVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    FilterTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    FilterBtnCancelTxt = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    FilterBtnConfirmTxt = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.BtnBindTab = {}
  self.FilterListTab = {}
end

function c_UMG_FilterGem_Popup_V2:OnUnInitialize()
end

function c_UMG_FilterGem_Popup_V2:OnShow()
  self.BtnBindTab = {}
  self:InitTrans()
  self:Init()
end

function c_UMG_FilterGem_Popup_V2:InitTrans()
  local prefixConfirm = "<RickTextImage_Input Key=\"Gamepad_Y\">"
  local prefixReset = "<RickTextImage_Input Key=\"Gamepad_X\">"
  local ConfirmContext = _SP.MultiLanguageManager:GetLanguageTransData(1700000029)
  local ResetContext = _SP.MultiLanguageManager:GetLanguageTransData(1010800021)
  self:SetWidgetLuaBindingValue("FilterBtnConfirmTxt", ConfirmContext)
  self:SetWidgetLuaBindingValue("FilterBtnCancelTxt", ResetContext)
  self:SetWidgetLuaBindingValue("UMG_Popup_Bottom_Button_Btn_1_Key_Console_WBPText", prefixConfirm)
  self:SetWidgetLuaBindingValue("UMG_Popup_Bottom_Button_Btn_2_Key_Console_WBPText", prefixReset)
end

function c_UMG_FilterGem_Popup_V2:OnHidden()
  if self.UniViewFilterListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.UniViewFilterListHandle)
    self.UniViewFilterListHandle = nil
  end
  for _, v in pairs(self.BtnBindTab) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BtnBindTab = {}
end

function c_UMG_FilterGem_Popup_V2:Init()
  local args = self.ParentSubModule:GetArgs()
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
  local FilterListTabLen = #self.FilterListTab
  self.UniViewFilterListHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.OnRefreshList)
  self.WidgetBP.UniFallView:BP_SetListItems(FilterListTabLen)
end

function c_UMG_FilterGem_Popup_V2:OnRefreshList(DelegateID, Index, Widget)
  Index = Index + 1
  _SP.Logger.Log("c_UMG_FilterGem_Popup_V2 : OnRefreshList  Begin Index:" .. Index)
  if not self.FilterListTab[Index] or not self.FilterListTab[Index].Id then
    _SP.Logger.LogWarn("c_UMG_FilterGem_Popup_V2 : OnRefreshList  Index:" .. Index .. " is nil")
    return
  end
  Widget:WBPSetState(0)
  local transID = self.FilterListTab[Index].Id
  Widget.Text_Filter:SetText(_SP.MultiLanguageManager:GetLanguageTransData(transID))
  local checkState = 1 == self.FilterListTab[Index].Val
  Widget.UMG_Common_CheckBox:WBPSetActive(checkState)
  if self.BtnBindTab[Widget] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BtnBindTab[Widget])
  end
  self.BtnBindTab[Widget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, function()
    self:OnClicked_ItemButton(Index)
  end)
  _SP.UIManager:SetNavigationContextId(Widget, 1)
end

function c_UMG_FilterGem_Popup_V2:OnClicked_ItemButton(Index)
  local ItemWidget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(Index - 1)
  if ItemWidget then
    local CheckState = 1 == self.FilterListTab[Index].Val
    if CheckState then
      self.FilterListTab[Index].Val = 0
    else
      self.FilterListTab[Index].Val = 1
    end
    ItemWidget.UMG_Common_CheckBox:WBPSetActive(not CheckState)
    _SP.Logger.Log(string.format("c_UMG_FilterGem_Popup_V2 : OnClicked_ItemButton  Index:%d   CheckState:%d", Index, self.FilterListTab[Index].Val))
  else
    _SP.Logger.LogWarn(string.format("c_UMG_FilterGem_Popup_V2:OnClicked_ItemButton  Index:%d   Widget is nil", Index))
  end
end

function c_UMG_FilterGem_Popup_V2:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  if self.closeCallBack then
    self.closeCallBack(self.luaObject)
  end
  self.ParentSubModule:TryExitSystem()
end

function c_UMG_FilterGem_Popup_V2:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  if self.cancelCallBack then
    self.cancelCallBack(self.luaObject)
  end
  local ItemsNum = self.WidgetBP.UniFallView:GetListItems()
  for i = 1, ItemsNum do
    local ItemWidget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(i - 1)
    if ItemWidget then
      ItemWidget.UMG_Common_CheckBox:WBPSetActive(false)
    end
  end
  local FilterListTabLen = #self.FilterListTab
  for i = 1, FilterListTabLen do
    self.FilterListTab[i].Val = 0
  end
end

function c_UMG_FilterGem_Popup_V2:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  if self.confirmCallBack then
    self.confirmCallBack(self.luaObject, self.FilterListTab)
  end
  self.ParentSubModule:TryExitSystem()
end

function c_UMG_FilterGem_Popup_V2:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  if self.cancelCallBack then
    self.cancelCallBack(self.luaObject)
  end
  self.ParentSubModule:TryExitSystem()
end

return c_UMG_FilterGem_Popup_V2
