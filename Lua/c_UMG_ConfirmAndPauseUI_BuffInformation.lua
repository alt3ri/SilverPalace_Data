local c_UMG_ConfirmAndPauseUI_BuffInformation = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ConfirmAndPauseUI_BuffInformation:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_Buff_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Buff_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_Buff_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Buff_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_Buff_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Buff_3_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WidgetBinding.Text_Title_Text = ""
  self.WidgetBinding.HorizontalBox_Buff_1_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.HorizontalBox_Buff_2_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.HorizontalBox_Buff_3_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Txt_Buff_1_Text = ""
  self.WidgetBinding.Txt_Buff_2_Text = ""
  self.WidgetBinding.Txt_Buff_3_Text = ""
  self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", 1880000125)
  self.DungeonModule = self:GetOtherSubModule("DungeonModule")
  self.DungeonUIDispatcherModule = self:GetOtherSubModule("DungeonUIDispatcher")
end

function c_UMG_ConfirmAndPauseUI_BuffInformation:OnUnInitialize()
end

function c_UMG_ConfirmAndPauseUI_BuffInformation:OnShow()
  if not self.DungeonUIDispatcherModule then
    return
  end
  local CurLayerID = self.DungeonUIDispatcherModule:GetCurAbyssLayerID()
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_AbyssLayerTable, CurLayerID)
  if Config and Config.BuffDesc and type(Config.BuffDesc) == "table" then
    for index, Desc in pairs(Config.BuffDesc) do
      self:SetWidgetLuaBindingValue("HorizontalBox_Buff_" .. tostring(index) .. "_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingLocalizedText("Txt_Buff_" .. tostring(index) .. "_Text", Desc)
    end
  end
end

function c_UMG_ConfirmAndPauseUI_BuffInformation:OnHidden()
end

return c_UMG_ConfirmAndPauseUI_BuffInformation
