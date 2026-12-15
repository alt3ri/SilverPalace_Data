local s_BW_UM_CoreCollection = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_UM_CoreCollection:OnConstruct()
end

function s_BW_UM_CoreCollection:OnInitialize()
end

function s_BW_UM_CoreCollection:OnUnInitialize()
end

function s_BW_UM_CoreCollection:Send_CS_URBAN_MEMORY_SUBMIT_REQUEST_Req(UrbanMemoryID, SubmitItemList)
  local ReqBody = {urban_memory_id = UrbanMemoryID, submit_items = SubmitItemList}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_URBAN_MEMORY_SUBMIT_REQUEST, ReqBody, true)
end

return s_BW_UM_CoreCollection
