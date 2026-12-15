local c_UMG_BigMap_Comp_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMap_Comp_Base:SetParentController(ParentController)
  self.ParentController = ParentController
end

function c_UMG_BigMap_Comp_Base:OnLoadData(TagInfo, WaitingList)
end

return c_UMG_BigMap_Comp_Base
