local c_UMG_DungeonTestUI_InputBox_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_DungeonTestUI_InputBox_Base:OnInitialize()
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_InputBox_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_DungeonTestUI_InputBox_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_InputBox_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_DungeonTestUI_InputBox_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_InputBox_Base:OnShow Please override this function on Controller")
end

function c_UMG_DungeonTestUI_InputBox_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_InputBox_Base:OnHidden Please override this function on Controller")
end

return c_UMG_DungeonTestUI_InputBox_Base
