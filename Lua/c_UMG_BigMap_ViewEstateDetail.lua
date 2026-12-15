local c_UMG_BigMap_ViewEstateDetail = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Comp_Base")

function c_UMG_BigMap_ViewEstateDetail:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Option_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
end

function c_UMG_BigMap_ViewEstateDetail:OnUnInitialize()
end

function c_UMG_BigMap_ViewEstateDetail:OnShow()
  self:SetWidgetLuaBindingLocalizedText("Txt_Option_Text", 1970000023)
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_WBPText", 1000001001)
end

function c_UMG_BigMap_ViewEstateDetail:OnHidden()
end

function c_UMG_BigMap_ViewEstateDetail:OnLoadData(TagInfo, WaitingList)
  self.TagInfo = TagInfo
  if not self.TagInfo then
    return
  end
end

function c_UMG_BigMap_ViewEstateDetail:BindEvent_Btn_Click_OnClicked()
  if self.ParentController and self.ParentController.JumpToSelectedHouse then
    self.ParentController:JumpToSelectedHouse()
  end
end

return c_UMG_BigMap_ViewEstateDetail
