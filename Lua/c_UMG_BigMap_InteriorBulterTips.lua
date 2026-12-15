local c_UMG_BigMap_InteriorBulterTips = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Comp_Base")

function c_UMG_BigMap_InteriorBulterTips:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
end

function c_UMG_BigMap_InteriorBulterTips:OnUnInitialize()
end

function c_UMG_BigMap_InteriorBulterTips:OnShow()
  self:SetInteriorHouseTeleportTextLimitText()
end

function c_UMG_BigMap_InteriorBulterTips:OnHidden()
end

function c_UMG_BigMap_InteriorBulterTips:SetInteriorHouseTeleportTextLimitText()
  self:SetWidgetLuaBindingLocalizedText("Text_Limit_Text", 1925100041)
end

function c_UMG_BigMap_InteriorBulterTips:SetButlerRewardAvailableText()
  self.WidgetBP:WBPSetState(0)
  self:SetWidgetLuaBindingValue("Text_Limit_Text", "<img id=\"T_Map_Exclamation_Point\"/>" .. _SP.MultiLanguageManager:GetLanguageTransData(1925100255))
end

function c_UMG_BigMap_InteriorBulterTips:OnLoadData(TagInfo, WaitingList)
  self.TagInfo = TagInfo
  if not self.TagInfo then
    return
  end
end

return c_UMG_BigMap_InteriorBulterTips
