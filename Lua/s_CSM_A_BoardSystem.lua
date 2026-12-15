local s_CSM_A_AnnounceData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_A_AnnounceData:OnConstruct()
end

function s_CSM_A_AnnounceData:OnInitialize()
end

function s_CSM_A_AnnounceData:OnUnInitialize()
end

function s_CSM_A_AnnounceData:OpenAnnouncePanel()
  local AnnounceDataModule = self:GetOtherSubModule("AnnounceData")
  if not AnnounceDataModule then
    return
  end
  local WidgetTable = AnnounceDataModule:GetWidgetTable()
  self.ViewModel:GetWidgetLuaObject("UMG_BulletinBoard_Main"):GeneratePanel(WidgetTable)
end

return s_CSM_A_AnnounceData
