local c_UMG_BigMonthCard_Weapon_Item = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_BigMonthCard_Weapon_Item:OnInitialize()
  self.BattlePassUISystem = self:GetSubModuleSystem("System")
  self:RegisterDelegateEvents()
end

function c_UMG_BigMonthCard_Weapon_Item:OnUnInitialize()
  self:UnRegisterDelegateEvents()
end

function c_UMG_BigMonthCard_Weapon_Item:OnShow()
end

function c_UMG_BigMonthCard_Weapon_Item:OnHidden()
end

function c_UMG_BigMonthCard_Weapon_Item:OnLoadIcon(Texture, Widget)
  if Texture and Widget then
    local Material = Widget:GetDynamicMaterial()
    if Material then
      Material:SetTextureParameterValue("BaseTexture", Texture)
    end
  end
end

function c_UMG_BigMonthCard_Weapon_Item:OnCarouselMotiveFinished(...)
  self:RefreshMotiveShow()
  self.WidgetBP:PlayAnimation(self.WidgetBP.Switch_In)
end

function c_UMG_BigMonthCard_Weapon_Item:RegisterDelegateEvents()
  self:UnRegisterDelegateEvents()
  if self.BattlePassUISystem and not self.OnCarouselMotiveFinishedDeleID then
    self.OnCarouselMotiveFinishedDeleID = self.BattlePassUISystem:RegisterCarouselMotiveFinishedDelegate(self, self.OnCarouselMotiveFinished)
  end
end

function c_UMG_BigMonthCard_Weapon_Item:UnRegisterDelegateEvents()
  if self.BattlePassUISystem and self.OnCarouselMotiveFinishedDeleID then
    self.BattlePassUISystem:UnRegisterCarouselMotiveFinishedDelegate(self.OnCarouselMotiveFinishedDeleID)
    self.OnCarouselMotiveFinishedDeleID = nil
  end
end

function c_UMG_BigMonthCard_Weapon_Item:RefreshMotiveShow()
  if self.BattlePassUISystem then
    local CurrCarouseMotiveID = self.BattlePassUISystem:GetCurrCarouseMotiveID()
    if CurrCarouseMotiveID then
      local IconPath = self.BattlePassUISystem:GetMotiveIconPath(CurrCarouseMotiveID)
      if not IconPath or "" == IconPath then
        _SP.Logger.LogWarn("c_UMG_BigMonthCard_Weapon_Item RefreshMotiveShow \230\137\190\228\184\141\229\136\176ID\229\175\185\229\186\148\229\155\190\230\160\135\232\181\132\230\186\144\232\183\175\229\190\132\239\188\140\229\138\168\230\156\186ID\228\184\186:%s", CurrCarouseMotiveID)
        return
      end
      local IconLoader = self:GetIconLoader()
      if IconLoader then
        IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, self.WidgetBP.Img_WeaponItem)
      end
    end
  end
end

function c_UMG_BigMonthCard_Weapon_Item:BindEvent_Btn_CheckWeapon_OnClicked()
  if self.BattlePassUISystem then
    self.BattlePassUISystem:BroadcastCarouselClickedEvent()
  end
end

return c_UMG_BigMonthCard_Weapon_Item
