local c_UMG_SkinMysteryBox_Probability_List = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local CELL_WIDGET_NAMES = {
  "Item_Cell_2",
  "Item_Cell_3",
  "Item_Cell_4",
  "Item_Cell_5",
  "Item_Cell_6",
  "Item_Cell_7"
}
local CELL_WIDGET_COUNT = #CELL_WIDGET_NAMES

function c_UMG_SkinMysteryBox_Probability_List:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.FirstColumnInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_FirstColumn.BP_OnEntryInitialized, self, self.OnFirstColumnEntryInitialized)
  self.FirstColumnReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_FirstColumn.BP_OnEntryReleased, self, self.OnFirstColumnEntryReleased)
  self.ItemInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Item.BP_OnEntryInitialized, self, self.OnItemEntryInitialized)
  self.ItemReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Item.BP_OnEntryReleased, self, self.OnItemEntryReleased)
  self.TableData = nil
end

function c_UMG_SkinMysteryBox_Probability_List:OnUnInitialize()
  if self.FirstColumnInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.FirstColumnInitHandle)
    self.FirstColumnInitHandle = nil
  end
  if self.FirstColumnReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.FirstColumnReleaseHandle)
    self.FirstColumnReleaseHandle = nil
  end
  if self.ItemInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemInitHandle)
    self.ItemInitHandle = nil
  end
  if self.ItemReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemReleaseHandle)
    self.ItemReleaseHandle = nil
  end
end

function c_UMG_SkinMysteryBox_Probability_List:OnShow()
end

function c_UMG_SkinMysteryBox_Probability_List:OnHidden()
end

function c_UMG_SkinMysteryBox_Probability_List:SetTableData(TableData)
  self.TableData = TableData
  if not TableData then
    self.WidgetBP.UniFallView_FirstColumn:BP_ResetItems(0)
    self.WidgetBP.UniFallView_Item:BP_ResetItems(0)
    return
  end
  self.WidgetBP.UniFallView_FirstColumn:BP_ResetItems(#TableData.Rows + 1)
  self.WidgetBP.UniFallView_Item:BP_ResetItems(#TableData.Rows + 1)
end

function c_UMG_SkinMysteryBox_Probability_List:OnFirstColumnEntryInitialized(DelegateID, Index, Widget)
  if not self.TableData then
    return
  end
  local bFirstRow = 0 == Index
  local CellData = bFirstRow and self.TableData.Header[1] or self.TableData.Rows[Index][1]
  if not CellData then
    return
  end
  Widget.Title:SetVisibility(bFirstRow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  Widget.Content:SetVisibility(bFirstRow and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  local Text = self:GetCellText(CellData)
  if bFirstRow then
    Widget.Text_Title:SetText(Text)
  else
    Widget.Text_Content:SetText(Text)
  end
end

function c_UMG_SkinMysteryBox_Probability_List:OnFirstColumnEntryReleased(DelegateID, Index, Widget)
end

function c_UMG_SkinMysteryBox_Probability_List:OnItemEntryInitialized(DelegateID, Index, Widget)
  if not self.TableData then
    return
  end
  local bFirstRow = 0 == Index
  local Cells = bFirstRow and self.TableData.Header or self.TableData.Rows[Index]
  if not Cells then
    return
  end
  for CellIndex = 1, CELL_WIDGET_COUNT do
    local CellWidget = Widget[CELL_WIDGET_NAMES[CellIndex]]
    local CellData = Cells[CellIndex + 1]
    if not CellData then
      CellWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      CellWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      CellWidget.Title:SetVisibility(bFirstRow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      CellWidget.Content:SetVisibility(bFirstRow and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
      local Text = self:GetCellText(CellData)
      if bFirstRow then
        CellWidget.Text_Title:SetText(Text)
      else
        CellWidget.Text_Content:SetText(Text)
      end
    end
  end
end

function c_UMG_SkinMysteryBox_Probability_List:OnItemEntryReleased(DelegateID, Index, Widget)
end

function c_UMG_SkinMysteryBox_Probability_List:GetCellText(CellData)
  if CellData.TextID and CellData.TextID > 0 then
    return _SP.MultiLanguageManager:GetLanguageTransData(CellData.TextID)
  end
  return CellData.Text or ""
end

return c_UMG_SkinMysteryBox_Probability_List
