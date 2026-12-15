local c_UMG_DungeonTestUI_DungeonInfo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicListControllerBase)

function c_UMG_DungeonTestUI_DungeonInfo:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_ID_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Focus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
end

function c_UMG_DungeonTestUI_DungeonInfo:OnEntryWidgetInitialized(index, widget)
  local parent_controller = self:GetParentController()
  if nil == parent_controller then
    _SP.Logger.LogWarn("c_UMG_DungeonTestUI_DungeonInfo:OnEntryWidgetInitialized: Parent controller not found (index = %s)", tostring(index))
    return
  end
  self:SetDungeonData(parent_controller:GetDungeonData(index + 1))
end

function c_UMG_DungeonTestUI_DungeonInfo:OnShow()
end

function c_UMG_DungeonTestUI_DungeonInfo:OnHidden()
end

function c_UMG_DungeonTestUI_DungeonInfo:OnEntryWidgetReleased(index, widget)
end

function c_UMG_DungeonTestUI_DungeonInfo:OnUnInitialize()
end

function c_UMG_DungeonTestUI_DungeonInfo:BindEvent_Btn_ClickArea_OnClicked()
  if self._dungeon_data == nil then
    return
  end
  local parent_controller = self:GetParentController()
  if nil == parent_controller then
    return
  end
  parent_controller:SetCurrentDungeonID(self._dungeon_data.id)
end

function c_UMG_DungeonTestUI_DungeonInfo:GetDungeonData()
  return self._dungeon_data
end

function c_UMG_DungeonTestUI_DungeonInfo:SetDungeonData(dungeon_data)
  self._dungeon_data = dungeon_data
  self:Update()
end

function c_UMG_DungeonTestUI_DungeonInfo:Update()
  if self._dungeon_data == nil then
    self:SetWidgetLuaBindingValue("Txt_ID_Text", "")
    self:SetWidgetLuaBindingValue("Txt_Title_Text", "")
    self:SetWidgetLuaBindingValue("Panel_Focus_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self:SetWidgetLuaBindingValue("Txt_ID_Text", string.format("%d", self._dungeon_data.id))
  self:SetWidgetLuaBindingValue("Txt_Title_Text", self._dungeon_data.title)
  local parent_controller = self:GetParentController()
  self:SetWidgetLuaBindingValue("Panel_Focus_Visibility", nil ~= parent_controller and parent_controller:GetCurrentDungeonID() == self._dungeon_data.id and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

return c_UMG_DungeonTestUI_DungeonInfo
