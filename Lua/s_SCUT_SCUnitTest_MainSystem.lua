local s_SCUT_SCUnitTest_MainSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_SCUT_SCUnitTest_MainSystem:OnInitialize()
end

function s_SCUT_SCUnitTest_MainSystem:OnUnInitialize()
end

function s_SCUT_SCUnitTest_MainSystem:AddSCS(Slot, SCSID, Quality, Level, SCSNum)
  local OutsideAttribute = self:GetOtherSubModule("OutsideAttribute")
  if not OutsideAttribute then
    return
  end
  local SilverCreatureOutsideAttribute = OutsideAttribute:GetSubModuleSystem("SilverCreatureOutsideAttribute")
  if not SilverCreatureOutsideAttribute then
    return
  end
  local Attribute_Map = SilverCreatureOutsideAttribute:GetInitAttribute(SCSID, Quality, Level)
  local AttributeInitDatas = OutsideAttribute.Utility:BuildFSPAttributeInitDatas(0, SCSID, 0, Attribute_Map)
  self.ParentSubModule.MainModule.SubModules.SilverCreatureSystem.SubSystems.SCSSystem:AddSPSilverCreatureSummoned(Slot, SCSID, SCSNum, AttributeInitDatas)
  self.ParentSubModule.MainModule.SubModules.SilverCreatureSystem.SubSystems.SCSSystem:SCSEnterFight()
end

function s_SCUT_SCUnitTest_MainSystem:RemoveSCS(Slot)
  self.ParentSubModule.MainModule.SubModules.SilverCreatureSystem.SubSystems.SCSSystem:RemoveSPSilverCreatureSummoned(Slot)
end

return s_SCUT_SCUnitTest_MainSystem
