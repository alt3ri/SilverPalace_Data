local s_CSM_SUI_PurchasePopupGift = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SUI_PurchasePopupGift:OnConstruct()
end

function s_CSM_SUI_PurchasePopupGift:OnInitialize()
  self.Delegate_UpdateCoin = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_RefreshPopItemInfo = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_UpdateCoin = _SP.DeclarationUtil.LuaDelegate()
end

function s_CSM_SUI_PurchasePopupGift:OnUnInitialize()
  self.Delegate_UpdateCoin:UnBind()
  self.Delegate_RefreshPopItemInfo:UnBind()
end

function s_CSM_SUI_PurchasePopupGift:OpenPopup(ItemId, GoodName)
  self.Delegate_RefreshPopItemInfo:ExecuteIfBind(ItemId, GoodName)
end

function s_CSM_SUI_PurchasePopupGift:SetIsShowNow(IsShowNow)
  self.IsShowNow = IsShowNow
end

function s_CSM_SUI_PurchasePopupGift:ClosePopup()
  if self.IsShowNow then
    self:SetIsShowNow(false)
    self.ParentSubModule:SetMethodPopupOpen(false)
    self.Delegate_UpdateCoin:ExecuteIfBind()
  end
end

return s_CSM_SUI_PurchasePopupGift
