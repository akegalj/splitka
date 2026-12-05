{-# LANGUAGE CPP #-}
{-# LANGUAGE LambdaCase #-}
----------------------------------------------------------------------------
{-# LANGUAGE OverloadedStrings #-}

----------------------------------------------------------------------------
module Main where

----------------------------------------------------------------------------

import Miso
import Miso.Html (br_, button_, div_, onClick, span_)
import Miso.Html.Property (class_, classes_)
import Miso.Lens

----------------------------------------------------------------------------

-- | Sum type for App events
data Action
  = AddOne
  | SubtractOne
  | SayHelloWorld
  deriving (Show, Eq)

-- NOTE: see https://github.com/haskell-miso/sampler/blob/main/app/Main.hs
-- NOTE: `hs_start` export should be defined before main
----------------------------------------------------------------------------

-- | WASM export, required when compiling w/ the WASM backend.
#ifdef WASM
#ifndef INTERACTIVE
foreign export javascript "hs_start" main :: IO ()
#endif
#endif
----------------------------------------------------------------------------

-- | Entry point for a miso application
main :: IO ()
#ifdef INTERACTIVE
main = reload defaultEvents app
#else
main = startApp defaultEvents app
#endif
----------------------------------------------------------------------------

-- | `vcomp` takes as arguments the initial model, update function, view function
app :: App Int Action
app =
  (component 0 updateModel viewModel)
    { -- NOTE: we fetch global style in index.html
      --       this way style is fatched before app is initialized
      -- styles =
      --   [ Href "https://cdn.jsdelivr.net/npm/bulma@1.0.4/css/bulma.min.css" True
      --   , Style cssUtils
      --   ]
      scripts = []
    }

----------------------------------------------------------------------------

-- | Updates model, optionally introduces side effects
updateModel :: Action -> Effect context props Int Action
updateModel = \case
  AddOne -> this += 1
  SubtractOne -> this -= 1
  SayHelloWorld -> io_ $ do
    alert "Hello World"
    consoleLog "Hello World"

----------------------------------------------------------------------------

-- | Constructs a virtual DOM from a model
viewModel :: Int -> View context props Int Action
viewModel _x =
  vfrag
    [ div_
        [classes_ ["columns", "is-mobile"]]
        [ div_
            [classes_ ["column", "is-1"]]
            [ div_ [] ["Jul"]
            , div_ [] ["18"]
            ]
        , div_ [classes_ ["column", "is-1"]] ["icon"]
        , div_
            [classes_ ["column", "is-9"]]
            [ div_ [] ["Cuga pizza"]
            , div_ [] ["You paid €32.00"]
            ]
        , div_
            [classes_ ["column", "is-1", "has-text-right"]]
            [ div_ [] ["you lent"]
            , div_ [] ["€16.00"]
            ]
        ]
    ]

----------------------------------------------------------------------------