local c_UMG_SelectGift_ListCard_Weapon = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_SelectGift_ListCard_Weapon:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    RichText_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_OwnerNumber_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Identity_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Btn_View_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Select_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_WeaponName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_CardWeapon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture
  }
  self.EntryWidgetIndex = nil
  self:SetWidgetLuaBindingLocalizedText("UMG_Btn_View_UMG_InputPrompt_WBPText", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("RichText_Name_Text", 1010700197)
end

function c_UMG_SelectGift_ListCard_Weapon:OnUnInitialize()
end

function c_UMG_SelectGift_ListCard_Weapon:OnShow()
end

function c_UMG_SelectGift_ListCard_Weapon:OnHidden()
end

function c_UMG_SelectGift_ListCard_Weapon:OnEntryWidgetReleased(index, widget)
  self.MotiveID = nil
  self.EntryWidgetIndex = nil
  local AnimTime = self.WidgetBP.Select_In:GetEndTime() - 0.01
  self:PlayAnimation("Select_In", AnimTime, 1, 1, 1)
end

function c_UMG_SelectGift_ListCard_Weapon:OnEntryWidgetInitialized(index, widget)
  self.ParentController = self:GetParentController()
  if not self.ParentController then
    _SP.Logger.LogWarn("c_UMG_SelectGift_ListCard_Weapon:OnInitialize: ParentController is nil ")
    return
  end
  self.EntryWidgetIndex = index
  self:SetMotiveID()
  self:UpdateMotiveUIInfo()
  if 0 == self.EntryWidgetIndex then
    self:UpdateSelectState(self.EntryWidgetIndex)
  end
end

function c_UMG_SelectGift_ListCard_Weapon:SetMotiveID()
  self.MotiveID = self.ParentController:GetSelectGiftIDByEntryIndex(self.EntryWidgetIndex)
  if not self.MotiveID then
    _SP.Logger.LogWarn("c_UMG_SelectGift_ListCard_Weapon:SetMotiveID: MotiveID is nil ")
  end
end

function c_UMG_SelectGift_ListCard_Weapon:UpdateMotiveUIInfo()
  local PlayerDetailDataModule = self.ParentController.PlayerDetailDataModule
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_SelectGift_ListCard_Weapon:PlayerDetailDataModule is nil ")
    return
  end
  local PortraitImgPath = PlayerDetailDataModule:GetMotivePortraitPathByTableID(self.MotiveID)
  self:LoadIcon(PortraitImgPath, self, self.OnLoadPortraitImg)
  local MotiveCount = PlayerDetailDataModule:GetMotiveCount(self.MotiveID)
  self.WidgetBinding.Text_OwnerNumber_Text = MotiveCount
  local MotiveRare = PlayerDetailDataModule:GetMotiveRareFromTableID(self.MotiveID)
  self.WidgetBP.UniFallView_Weapon:BP_SetListItems(MotiveRare)
  local MotiveNameTranKey = PlayerDetailDataModule:GetMotiveNameByTableID(self.MotiveID)
  self:SetWidgetLuaBindingLocalizedText("Text_WeaponName_Text", MotiveNameTranKey)
  local MotiveIDentityID = PlayerDetailDataModule:GetMotiveIdentityFromTableID(self.MotiveID)
  local IdentityConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, MotiveIDentityID)
  if IdentityConfig then
    self:SetWidgetLuaBindingLocalizedText("Text_Identity_Text", IdentityConfig.Name or 0)
    local IdentityIconPath = IdentityConfig.IconPath
    self:LoadIcon(IdentityIconPath, self, self.OnLoadIdentityIcon)
  end
end

function c_UMG_SelectGift_ListCard_Weapon:OnLoadPortraitImg(Texture)
  if not Texture then
    return
  end
  self:SetWidgetLuaBindingValue("Img_CardWeapon_SetBrushFromTexture", Texture)
end

function c_UMG_SelectGift_ListCard_Weapon:OnLoadIdentityIcon(Texture)
  if not Texture then
    return
  end
  self:SetWidgetLuaBindingValue("Img_Icon_SetBrushFromTexture", Texture)
end

function c_UMG_SelectGift_ListCard_Weapon:UpdateSelectState(SlectGiftIndex)
  if self.EntryWidgetIndex == SlectGiftIndex then
    self:StopAnimation("Select_Out")
    self:PlayAnimation("Select_In")
  else
    self:StopAnimation("Select_In")
    self:PlayAnimation("Select_Out")
  end
end

function c_UMG_SelectGift_ListCard_Weapon:BindEvent_Btn_ClickArea_OnClicked()
  self.ParentController:UpdateSelectGiftWidgetSelectState(self.EntryWidgetIndex)
end

function c_UMG_SelectGift_ListCard_Weapon:BindEvent_UMG_Btn_View_Btn_Click_OnClicked()
  self.ParentController:PreviewMotiveList(self.MotiveID)
end

return c_UMG_SelectGift_ListCard_Weapon
