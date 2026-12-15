local c_UMG_ItemExchangeUI_Item = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ItemExchangeUI_Item:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
end

function c_UMG_ItemExchangeUI_Item:OnUnInitialize()
end

function c_UMG_ItemExchangeUI_Item:OnShow()
end

function c_UMG_ItemExchangeUI_Item:OnHidden()
end

function c_UMG_ItemExchangeUI_Item:SetItemExchangeList(InDataList)
  if not InDataList then
    _SP.Logger.LogWarn("c_UMG_ItemExchangeUI_Item:SetItemExchangeList InDataList is nil")
    return
  end
  self.DataList = InDataList
  self.WidgetBP.UniFallView_Left:BP_SetListItems(#self.DataList.SourceItemDataList)
  self.WidgetBP.UniFallView_Right:BP_SetListItems(#self.DataList.TargetItemDataList)
end

function c_UMG_ItemExchangeUI_Item:StartAnimation()
  self.WidgetBP:StopAllAnimations()
  self.WidgetBP:PlayAnimation("Anim_Exchange")
end

function c_UMG_ItemExchangeUI_Item:BindEvent_UniFallView_Left_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  self:BindItem(Index, EntryControllerID, "SourceItemDataList")
end

function c_UMG_ItemExchangeUI_Item:BindEvent_UniFallView_Left_BP_OnEntryReleased(Index, Widget, EntryControllerID)
  self:UnBindOnClickedItem(EntryControllerID)
end

function c_UMG_ItemExchangeUI_Item:BindEvent_UniFallView_Right_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  self:BindItem(Index, EntryControllerID, "TargetItemDataList")
end

function c_UMG_ItemExchangeUI_Item:BindEvent_UniFallView_Right_BP_OnEntryReleased(Index, Widget, EntryControllerID)
  self:UnBindOnClickedItem(EntryControllerID)
end

function c_UMG_ItemExchangeUI_Item:BindItem(Index, EntryControllerID, Type)
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_ItemCompose:BindEvent_List_Equip_BP_OnEntryInitialized EntryController is nil")
    return
  end
  Index = Index + 1
  local ItemData = self.DataList[Type][Index]
  if not ItemData then
    _SP.Logger.LogWarn("c_UMG_ItemCompose:BindEvent_List_Equip_BP_OnEntryInitialized ItemData is nil")
    return
  end
  local ItemID = ItemData.ItemID or 0
  EntryController:SetTag_Slot_Empty("None")
  EntryController:SetItemID(ItemID)
  EntryController:BindClickedEvent_Btn_ClickArea(self, self.OnClickedItem, Type, Index)
  local ShowText = ""
  if "SourceItemDataList" == Type then
    if ItemData.CurrentCount < ItemData.RequiredCount then
      ShowText = "<S_Red20>" .. math.floor(ItemData.CurrentCount) .. "</>/" .. math.floor(ItemData.RequiredCount)
    else
      ShowText = math.floor(ItemData.CurrentCount) .. "/" .. math.floor(ItemData.RequiredCount)
    end
  else
    ShowText = math.floor(ItemData.RequiredCount)
  end
  EntryController:SetItemCountText(ShowText)
end

function c_UMG_ItemExchangeUI_Item:UnBindOnClickedItem(EntryControllerID)
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_ItemCompose:BindEvent_List_Equip_BP_OnEntryInitialized EntryController is nil")
    return
  end
  EntryController:UnBindClickedEvent_Btn_ClickArea()
end

function c_UMG_ItemExchangeUI_Item:OnClickedItem(Type, Index)
  self:OpenFloatingWindow(Type, Index)
end

function c_UMG_ItemExchangeUI_Item:OpenFloatingWindow(Type, Index)
  local RewardIdList = {}
  local CurClickIndex = 1
  if "SourceItemDataList" == Type then
    CurClickIndex = Index
  else
    CurClickIndex = Index + #self.DataList.SourceItemDataList
  end
  for i, v in ipairs(self.DataList.SourceItemDataList) do
    RewardIdList[#RewardIdList + 1] = tonumber(v.ItemID)
  end
  for i, v in ipairs(self.DataList.TargetItemDataList) do
    RewardIdList[#RewardIdList + 1] = tonumber(v.ItemID)
  end
  local args = {ItemListIds = RewardIdList, CurClickIndex = CurClickIndex}
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    Popup:OnShowPropsTips(args)
  end
end

return c_UMG_ItemExchangeUI_Item
