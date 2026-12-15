local M = {}
local DEFAULT_CLICK_WAIT_TIME = 10
local FOLLOWUP_CLICK_WAIT_TIME = 5
local DEFAULT_TIMEOUT = 600
local DEFAULT_JUMP_USER_WIDGET = "UMG_MainUIController"

local function BuildKeepList()
  return {
    {
      StrategyName = "Keep_DefaultContext",
      AttributeList = {
        {Key = "Scene", ContextName = "Scene"},
        {Key = "WorldId", ContextName = "WorldId"}
      }
    }
  }
end

local function BuildJumpNode(jumpId)
  return {
    StrategyName = "UITestSystemJump",
    NodeType = "Leaf",
    EnterCondition = "",
    ExitCondition = "",
    WaitTime = 0,
    Timeout = DEFAULT_TIMEOUT,
    AttributeList = {
      {Key = "UserWidget", Value = DEFAULT_JUMP_USER_WIDGET},
      {
        Key = "JumpId",
        Value = tostring(jumpId)
      }
    }
  }
end

local function BuildClickNode(action, waitTime)
  return {
    StrategyName = "UITestButtonClick",
    NodeType = "Leaf",
    EnterCondition = "",
    ExitCondition = "",
    WaitTime = waitTime or DEFAULT_CLICK_WAIT_TIME,
    Timeout = DEFAULT_TIMEOUT,
    AttributeList = {
      {
        Key = "UserWidget",
        Value = action.UserWidget
      },
      {
        Key = "Target",
        Value = action.Target
      }
    }
  }
end

local function BuildEditableTextNode(action, waitTime)
  return {
    StrategyName = "UITestEditableTextInput",
    NodeType = "Leaf",
    EnterCondition = "",
    ExitCondition = "",
    WaitTime = waitTime or DEFAULT_CLICK_WAIT_TIME,
    Timeout = DEFAULT_TIMEOUT,
    AttributeList = {
      {
        Key = "UserWidget",
        Value = action.UserWidget
      },
      {
        Key = "Target",
        Value = action.Target
      },
      {
        Key = "Text",
        Value = action.Text or ""
      }
    }
  }
end

function M.BuildSystemConfig(systemName, actions, jumpId)
  local modeName = "UIAutoTest_" .. systemName
  local childList = {}
  local hasJump = type(jumpId) == "string" and "" ~= jumpId
  if hasJump then
    childList[#childList + 1] = BuildJumpNode(jumpId)
  end
  for i = 1, #(actions or {}) do
    local waitTime = 1 == i and DEFAULT_CLICK_WAIT_TIME or FOLLOWUP_CLICK_WAIT_TIME
    local action = actions[i]
    if action and action.Kind == "EditableText" then
      childList[#childList + 1] = BuildEditableTextNode(action, waitTime)
    else
      childList[#childList + 1] = BuildClickNode(action, waitTime)
    end
  end
  return {
    TreeList = {
      {
        Mode = modeName,
        RootNode = {
          StrategyName = "Nothing",
          NodeType = "Sequence",
          EnterCondition = "",
          ExitCondition = "",
          WaitTime = 0,
          Timeout = DEFAULT_TIMEOUT,
          KeepList = BuildKeepList(),
          ChildList = childList
        }
      }
    }
  }
end

function M.BuildSuitConfig(systemName)
  local modeName = "UIAutoTest_" .. systemName
  local suitMode = "UIAutoTest_Suit_" .. systemName
  local importPath = "UIAutoTest_" .. systemName .. "/" .. modeName
  return {
    ParameterList = {
      Mode = suitMode,
      Gender = "Female",
      GMCommandList = {
        "init_gender 2",
        "task_clear",
        "jump_map 100001001001",
        "condition_unlock_all",
        "GMFullBag",
        "add_money 1 99999999",
        "add_money 2 99999999",
        "add_money 3 99999999",
        "add_money 6 99999999",
        "add_money 7 99999999",
        "add_money 8 99999999",
        "add_money 9 99999999",
        "add_money 10 99999999",
        "add_money 11 99999999",
        "add_money 12 99999999",
        "add_money 13 99999999",
        "add_money 16 99999999",
        "add_money 17 99999999",
        "add_money 18 99999999"
      }
    },
    desc = string.format("UIAutoTest \229\189\149\229\136\182\229\175\188\229\135\186\239\188\154\231\179\187\231\187\159 %s\239\188\136Saved \229\144\136\229\185\182\231\137\136\239\188\140\229\175\185\233\189\144 All_Suit_Single\239\188\137", systemName),
    Import = {
      "Base/EnterSplashAutoLoginCombined",
      importPath
    },
    TreeList = {
      {
        Mode = suitMode,
        RootNode = {
          StrategyName = "Nothing",
          NodeType = "Sequence",
          EnterCondition = "",
          ExitCondition = "",
          WaitTime = 0,
          Timeout = 999999,
          KeepList = BuildKeepList(),
          ChildList = {
            {
              NodeType = "ModeCombination",
              ReferencedMode = "EnterSplashAutoLoginCombined",
              BindList = {
                {
                  Key = "EnterWaitTime",
                  ParameterName = "EnterWaitTime"
                },
                {Key = "AccountId", ParameterName = "AccountId"},
                {Key = "Password", ParameterName = "Password"},
                {Key = "ServerName", ParameterName = "ServerName"},
                {
                  Key = "GMCommandList",
                  ParameterName = "GMCommandList"
                },
                {Key = "Gender", ParameterName = "Gender"},
                {
                  Key = "TextLanguage",
                  ParameterName = "TextLanguage"
                },
                {
                  Key = "VoiceLanguage",
                  ParameterName = "VoiceLanguage"
                }
              }
            },
            {
              StrategyName = "DisableErrorPanel",
              NodeType = "Leaf",
              EnterCondition = "",
              ExitCondition = "",
              WaitTime = 0,
              Timeout = 10
            },
            {
              StrategyName = "CloseAllGuide",
              NodeType = "Leaf",
              EnterCondition = "",
              ExitCondition = "",
              WaitTime = 0,
              Timeout = 60
            },
            {
              StrategyName = "CloseSwitchWalk",
              NodeType = "Leaf",
              EnterCondition = "",
              ExitCondition = "",
              WaitTime = 0,
              Timeout = 60
            },
            {
              StrategyName = "Custom_InitHardwareDevice",
              NodeType = "Leaf",
              EnterCondition = "",
              ExitCondition = "",
              WaitTime = 0,
              Timeout = 10,
              AttributeList = {
                {Key = "DeviceType", Value = 1}
              }
            },
            {
              NodeType = "ModeCombination",
              ReferencedMode = modeName,
              EnterCondition = "",
              ExitCondition = "",
              WaitTime = 5,
              Timeout = DEFAULT_TIMEOUT
            }
          }
        }
      }
    }
  }
end

return M
