local s_CSM_CMU_MaskingUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CMU_MaskingUISystem:ShowBg()
  self.ParentSubModule:OpenWidget("UMG_Common_Bg")
end

function s_CSM_CMU_MaskingUISystem:HideBg()
  self.ParentSubModule:CloseWidget("UMG_Common_Bg")
end

return s_CSM_CMU_MaskingUISystem
