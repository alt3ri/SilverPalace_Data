local c_UMG_Gem_Equip_CharacterList = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Gem_Equip_CharacterList:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TeamName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RecommendGem = _SP.CommonDefine.WidgetLuaBindingType.FText,
    KeyTipsVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Gem_NotSingleTmpInfoVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Gem_NotTmpClickVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Gem_NotTmpInfoVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RecommendBtnIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    HandleKey_LeftBtn_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HandleKey_RightBtn_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HandleKey_SelectCharacterBtn_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.GemUISystem = self.ParentSubModule.SubSystems.GemUISystem
  self:SetWidgetLuaBindingLocalizedText("HandleKey_LeftBtn_Text", 1000001060)
  self:SetWidgetLuaBindingLocalizedText("HandleKey_RightBtn_Text", 1000001061)
  self:SetWidgetLuaBindingLocalizedText("HandleKey_SelectCharacterBtn_Text", 1000001054)
end

function c_UMG_Gem_Equip_CharacterList:OnUnInitialize()
end

function c_UMG_Gem_Equip_CharacterList:OnShow()
  self:SetWidgetLuaBindingLocalizedText("RecommendGem", 1700000012)
  self:CheckIsTmpTeam()
end

function c_UMG_Gem_Equip_CharacterList:CheckIsTmpTeam()
  if self.GemUISystem:IsTmpTeam() then
    self:SetWidgetLuaBindingValue("Gem_NotTmpInfoVisi", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Gem_NotTmpClickVisi", UE.ESlateVisibility.Collapsed)
    if self.GemUISystem:IsMultiTmpTeam() then
      self:SetWidgetLuaBindingValue("Gem_NotSingleTmpInfoVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self:SetWidgetLuaBindingValue("Gem_NotSingleTmpInfoVisi", UE.ESlateVisibility.Collapsed)
    end
  else
    self:SetWidgetLuaBindingValue("Gem_NotTmpInfoVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Gem_NotTmpClickVisi", UE.ESlateVisibility.Visible)
    self:SetWidgetLuaBindingValue("Gem_NotSingleTmpInfoVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_Gem_Equip_CharacterList:OnHidden()
end

function c_UMG_Gem_Equip_CharacterList:PopRecommendTips(type)
  if 1 == type then
    self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1700000038)
  elseif 2 == type then
    local args = {}
    args.title = _SP.MultiLanguageManager:GetLanguageTransData(1019900004)
    args.content = _SP.MultiLanguageManager:GetLanguageTransData(1700000024)
    args.isNotShowClose = true
    
    function args.confirmCallBack()
      self.GemUISystem:ApplyRecommendGem()
    end
    
    function args.cancelCallBack()
    end
    
    self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):OnOpenDialog(args)
  end
end

function c_UMG_Gem_Equip_CharacterList:Btn_Left_OnButtonClicked()
  self.GemUISystem:QuickSwitchTeam(-1)
end

function c_UMG_Gem_Equip_CharacterList:Btn_Right_OnButtonClicked()
  self.GemUISystem:QuickSwitchTeam(1)
end

function c_UMG_Gem_Equip_CharacterList:Button_AllTeamList_OnButtonClicked()
  self.ViewModel:OpenWidget("UMG_Team_List")
end

function c_UMG_Gem_Equip_CharacterList:Button_Recommend_OnButtonClicked()
  if not self.GemUISystem:CheckRecommendGem() then
    self:PopRecommendTips(1)
    return
  end
  local teamCost = self.GemUISystem:GetPreviewTeamGemCost()
  if teamCost > 0 then
    self:PopRecommendTips(2)
    return
  end
  self.GemUISystem:ApplyRecommendGem()
end

return c_UMG_Gem_Equip_CharacterList
