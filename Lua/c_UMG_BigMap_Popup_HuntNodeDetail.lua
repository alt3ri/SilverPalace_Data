local c_UMG_BigMap_Popup_HuntNodeDetail = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Comp_Base")

function c_UMG_BigMap_Popup_HuntNodeDetail:OnInitialize()
  self.HuntModule = self:GetOtherSubModule("MonsterHunt")
  if not self.HuntModule then
    _SP.Logger.LogWarn("c_UMG_BigMap_Side_Hunt:OnInitialize_SubClass self.HuntModule is nil")
    return
  end
end

function c_UMG_BigMap_Popup_HuntNodeDetail:OnLoadData(TagInfo, WaitingList)
  self.TagInfo = TagInfo
  if not self.TagInfo then
    return
  end
  if not self.HuntNodeDetail then
    self.HuntNodeDetail = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_HuntProcessBoardUI/Controller/HuntNodeDetail/lt_Common_HuntNodeDetail").New(self.ParentSubModule, self.WidgetBP)
  end
  local NodeID = self.HuntModule:GetNodeIDByTagInfo(TagInfo)
  self.HuntNodeDetail:OpenNodeDetail(NodeID)
end

function c_UMG_BigMap_Popup_HuntNodeDetail:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BigMap_Popup_HuntNodeDetail:OnUnInitialize")
  if self.HuntNodeDetail then
    self.HuntNodeDetail:OnDestroy()
    self.HuntNodeDetail = nil
  end
  self.TagInfo = nil
  self.HuntModule = nil
end

function c_UMG_BigMap_Popup_HuntNodeDetail:OnShow()
end

function c_UMG_BigMap_Popup_HuntNodeDetail:OnHidden()
end

return c_UMG_BigMap_Popup_HuntNodeDetail
