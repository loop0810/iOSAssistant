//
//  AppLLMConfiguration.swift
//  AINativeiOSAssistantCore
//
//  Created by 魏安 on 2026/8/21.
//


import Foundation
import AssistantCore

struct AppLLMConfiguration {
      let endpoint: LLMEndpoint
      let model: String

      init?(environment: [String: String]) {
          // 任意一项缺失、为空或 URL 无效时返回 nil
          guard
              let endpointValue = environment["LLM_ENDPOINT"],
              let url = URL(string: endpointValue),
              url.scheme != nil,
              url.host != nil,
              let apiKey = environment["LLM_API_KEY"],
              !apiKey.isEmpty,
              let model = environment["LLM_MODEL"],
              !model.isEmpty
          else {
              return nil
          }

          // api_key由endpoint持有
          self.endpoint = LLMEndpoint(
              url: url,
              apiKey: apiKey
          )
          self.model = model
      }
  }
