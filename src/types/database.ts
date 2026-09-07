export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[]

export type Database = {
  // Allows to automatically instantiate createClient with right options
  // instead of createClient<Database, { PostgrestVersion: 'XX' }>(URL, KEY)
  __InternalSupabase: {
    PostgrestVersion: "14.5"
  }
  public: {
    Tables: {
      auditoria: {
        Row: {
          acao: string
          criado_em: string
          detalhes: Json | null
          entidade: string
          entidade_id: string | null
          id: string
          loja_id: string | null
          usuario_id: string | null
        }
        Insert: {
          acao: string
          criado_em?: string
          detalhes?: Json | null
          entidade: string
          entidade_id?: string | null
          id?: string
          loja_id?: string | null
          usuario_id?: string | null
        }
        Update: {
          acao?: string
          criado_em?: string
          detalhes?: Json | null
          entidade?: string
          entidade_id?: string | null
          id?: string
          loja_id?: string | null
          usuario_id?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "auditoria_loja_id_fkey"
            columns: ["loja_id"]
            isOneToOne: false
            referencedRelation: "lojas"
            referencedColumns: ["id"]
          },
        ]
      }
      categorias: {
        Row: {
          ativo: boolean
          atualizado_em: string
          criado_em: string
          id: string
          loja_id: string
          nome: string
          ordem: number
        }
        Insert: {
          ativo?: boolean
          atualizado_em?: string
          criado_em?: string
          id?: string
          loja_id: string
          nome: string
          ordem?: number
        }
        Update: {
          ativo?: boolean
          atualizado_em?: string
          criado_em?: string
          id?: string
          loja_id?: string
          nome?: string
          ordem?: number
        }
        Relationships: [
          {
            foreignKeyName: "categorias_loja_id_fkey"
            columns: ["loja_id"]
            isOneToOne: false
            referencedRelation: "lojas"
            referencedColumns: ["id"]
          },
        ]
      }
      clientes: {
        Row: {
          atualizado_em: string
          criado_em: string
          documento: string | null
          email: string | null
          endereco: string | null
          id: string
          loja_id: string
          nome: string
          observacoes: string | null
          telefone: string
        }
        Insert: {
          atualizado_em?: string
          criado_em?: string
          documento?: string | null
          email?: string | null
          endereco?: string | null
          id?: string
          loja_id: string
          nome: string
          observacoes?: string | null
          telefone: string
        }
        Update: {
          atualizado_em?: string
          criado_em?: string
          documento?: string | null
          email?: string | null
          endereco?: string | null
          id?: string
          loja_id?: string
          nome?: string
          observacoes?: string | null
          telefone?: string
        }
        Relationships: [
          {
            foreignKeyName: "clientes_loja_id_fkey"
            columns: ["loja_id"]
            isOneToOne: false
            referencedRelation: "lojas"
            referencedColumns: ["id"]
          },
        ]
      }
      contadores_pedido: {
        Row: {
          loja_id: string
          ultimo_numero: number
        }
        Insert: {
          loja_id: string
          ultimo_numero?: number
        }
        Update: {
          loja_id?: string
          ultimo_numero?: number
        }
        Relationships: [
          {
            foreignKeyName: "contadores_pedido_loja_id_fkey"
            columns: ["loja_id"]
            isOneToOne: true
            referencedRelation: "lojas"
            referencedColumns: ["id"]
          },
        ]
      }
      lojas: {
        Row: {
          atualizado_em: string
          cor_principal: string | null
          criado_em: string
          endereco: string | null
          facebook: string | null
          horario_funcionamento: string | null
          id: string
          instagram: string | null
          logotipo_url: string | null
          nome: string
          situacao: Database["public"]["Enums"]["situacao_loja"]
          slug: string
          texto_apresentacao: string | null
          whatsapp: string
        }
        Insert: {
          atualizado_em?: string
          cor_principal?: string | null
          criado_em?: string
          endereco?: string | null
          facebook?: string | null
          horario_funcionamento?: string | null
          id?: string
          instagram?: string | null
          logotipo_url?: string | null
          nome: string
          situacao?: Database["public"]["Enums"]["situacao_loja"]
          slug: string
          texto_apresentacao?: string | null
          whatsapp: string
        }
        Update: {
          atualizado_em?: string
          cor_principal?: string | null
          criado_em?: string
          endereco?: string | null
          facebook?: string | null
          horario_funcionamento?: string | null
          id?: string
          instagram?: string | null
          logotipo_url?: string | null
          nome?: string
          situacao?: Database["public"]["Enums"]["situacao_loja"]
          slug?: string
          texto_apresentacao?: string | null
          whatsapp?: string
        }
        Relationships: []
      }
      movimentacoes_estoque: {
        Row: {
          criado_em: string
          id: string
          justificativa: string | null
          loja_id: string
          origem: Database["public"]["Enums"]["origem_movimentacao_estoque"]
          pedido_id: string | null
          quantidade: number
          saldo_apos: number
          tipo: Database["public"]["Enums"]["tipo_movimentacao_estoque"]
          usuario_id: string | null
          variacao_id: string
        }
        Insert: {
          criado_em?: string
          id?: string
          justificativa?: string | null
          loja_id: string
          origem: Database["public"]["Enums"]["origem_movimentacao_estoque"]
          pedido_id?: string | null
          quantidade: number
          saldo_apos: number
          tipo: Database["public"]["Enums"]["tipo_movimentacao_estoque"]
          usuario_id?: string | null
          variacao_id: string
        }
        Update: {
          criado_em?: string
          id?: string
          justificativa?: string | null
          loja_id?: string
          origem?: Database["public"]["Enums"]["origem_movimentacao_estoque"]
          pedido_id?: string | null
          quantidade?: number
          saldo_apos?: number
          tipo?: Database["public"]["Enums"]["tipo_movimentacao_estoque"]
          usuario_id?: string | null
          variacao_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "movimentacoes_estoque_loja_id_fkey"
            columns: ["loja_id"]
            isOneToOne: false
            referencedRelation: "lojas"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "movimentacoes_estoque_pedido_id_fkey"
            columns: ["pedido_id"]
            isOneToOne: false
            referencedRelation: "pedidos"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "movimentacoes_estoque_variacao_id_fkey"
            columns: ["variacao_id"]
            isOneToOne: false
            referencedRelation: "variacoes"
            referencedColumns: ["id"]
          },
        ]
      }
      pedido_itens: {
        Row: {
          criado_em: string
          id: string
          pedido_id: string
          preco_unitario: number
          quantidade: number
          subtotal: number
          variacao_id: string
        }
        Insert: {
          criado_em?: string
          id?: string
          pedido_id: string
          preco_unitario: number
          quantidade: number
          subtotal?: number
          variacao_id: string
        }
        Update: {
          criado_em?: string
          id?: string
          pedido_id?: string
          preco_unitario?: number
          quantidade?: number
          subtotal?: number
          variacao_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "pedido_itens_pedido_id_fkey"
            columns: ["pedido_id"]
            isOneToOne: false
            referencedRelation: "pedidos"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "pedido_itens_variacao_id_fkey"
            columns: ["variacao_id"]
            isOneToOne: false
            referencedRelation: "variacoes"
            referencedColumns: ["id"]
          },
        ]
      }
      pedidos: {
        Row: {
          atualizado_em: string
          cancelado_em: string | null
          cliente_id: string | null
          criado_em: string
          desconto: number
          forma_pagamento: Database["public"]["Enums"]["forma_pagamento"]
          id: string
          loja_id: string
          motivo_cancelamento: string | null
          numero: number
          observacoes: string | null
          status: Database["public"]["Enums"]["status_pedido"]
          total: number
          valor_frete: number
          vendedor_id: string | null
        }
        Insert: {
          atualizado_em?: string
          cancelado_em?: string | null
          cliente_id?: string | null
          criado_em?: string
          desconto?: number
          forma_pagamento: Database["public"]["Enums"]["forma_pagamento"]
          id?: string
          loja_id: string
          motivo_cancelamento?: string | null
          numero: number
          observacoes?: string | null
          status?: Database["public"]["Enums"]["status_pedido"]
          total?: number
          valor_frete?: number
          vendedor_id?: string | null
        }
        Update: {
          atualizado_em?: string
          cancelado_em?: string | null
          cliente_id?: string | null
          criado_em?: string
          desconto?: number
          forma_pagamento?: Database["public"]["Enums"]["forma_pagamento"]
          id?: string
          loja_id?: string
          motivo_cancelamento?: string | null
          numero?: number
          observacoes?: string | null
          status?: Database["public"]["Enums"]["status_pedido"]
          total?: number
          valor_frete?: number
          vendedor_id?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "pedidos_cliente_id_fkey"
            columns: ["cliente_id"]
            isOneToOne: false
            referencedRelation: "clientes"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "pedidos_loja_id_fkey"
            columns: ["loja_id"]
            isOneToOne: false
            referencedRelation: "lojas"
            referencedColumns: ["id"]
          },
        ]
      }
      permissoes_papel: {
        Row: {
          atualizado_em: string
          chave: Database["public"]["Enums"]["chave_permissao"]
          concedida: boolean
          criado_em: string
          id: string
          loja_id: string
          papel: Database["public"]["Enums"]["papel_usuario"]
        }
        Insert: {
          atualizado_em?: string
          chave: Database["public"]["Enums"]["chave_permissao"]
          concedida?: boolean
          criado_em?: string
          id?: string
          loja_id: string
          papel: Database["public"]["Enums"]["papel_usuario"]
        }
        Update: {
          atualizado_em?: string
          chave?: Database["public"]["Enums"]["chave_permissao"]
          concedida?: boolean
          criado_em?: string
          id?: string
          loja_id?: string
          papel?: Database["public"]["Enums"]["papel_usuario"]
        }
        Relationships: [
          {
            foreignKeyName: "permissoes_papel_loja_id_fkey"
            columns: ["loja_id"]
            isOneToOne: false
            referencedRelation: "lojas"
            referencedColumns: ["id"]
          },
        ]
      }
      produto_fotos: {
        Row: {
          criado_em: string
          id: string
          ordem: number
          produto_id: string
          url: string
        }
        Insert: {
          criado_em?: string
          id?: string
          ordem?: number
          produto_id: string
          url: string
        }
        Update: {
          criado_em?: string
          id?: string
          ordem?: number
          produto_id?: string
          url?: string
        }
        Relationships: [
          {
            foreignKeyName: "produto_fotos_produto_id_fkey"
            columns: ["produto_id"]
            isOneToOne: false
            referencedRelation: "produtos"
            referencedColumns: ["id"]
          },
        ]
      }
      produtos: {
        Row: {
          ativo: boolean
          atualizado_em: string
          categoria_id: string | null
          criado_em: string
          descricao: string | null
          id: string
          loja_id: string
          nome: string
          preco_base: number
        }
        Insert: {
          ativo?: boolean
          atualizado_em?: string
          categoria_id?: string | null
          criado_em?: string
          descricao?: string | null
          id?: string
          loja_id: string
          nome: string
          preco_base: number
        }
        Update: {
          ativo?: boolean
          atualizado_em?: string
          categoria_id?: string | null
          criado_em?: string
          descricao?: string | null
          id?: string
          loja_id?: string
          nome?: string
          preco_base?: number
        }
        Relationships: [
          {
            foreignKeyName: "produtos_categoria_id_fkey"
            columns: ["categoria_id"]
            isOneToOne: false
            referencedRelation: "categorias"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "produtos_loja_id_fkey"
            columns: ["loja_id"]
            isOneToOne: false
            referencedRelation: "lojas"
            referencedColumns: ["id"]
          },
        ]
      }
      usuarios_loja: {
        Row: {
          ativo: boolean
          atualizado_em: string
          criado_em: string
          id: string
          loja_id: string | null
          nome: string
          papel: Database["public"]["Enums"]["papel_usuario"]
          user_id: string
        }
        Insert: {
          ativo?: boolean
          atualizado_em?: string
          criado_em?: string
          id?: string
          loja_id?: string | null
          nome: string
          papel: Database["public"]["Enums"]["papel_usuario"]
          user_id: string
        }
        Update: {
          ativo?: boolean
          atualizado_em?: string
          criado_em?: string
          id?: string
          loja_id?: string | null
          nome?: string
          papel?: Database["public"]["Enums"]["papel_usuario"]
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "usuarios_loja_loja_id_fkey"
            columns: ["loja_id"]
            isOneToOne: false
            referencedRelation: "lojas"
            referencedColumns: ["id"]
          },
        ]
      }
      variacoes: {
        Row: {
          ativo: boolean
          atualizado_em: string
          codigo_interno: string | null
          criado_em: string
          estoque: number
          estoque_minimo: number
          id: string
          nome: string
          preco: number | null
          produto_id: string
        }
        Insert: {
          ativo?: boolean
          atualizado_em?: string
          codigo_interno?: string | null
          criado_em?: string
          estoque?: number
          estoque_minimo?: number
          id?: string
          nome: string
          preco?: number | null
          produto_id: string
        }
        Update: {
          ativo?: boolean
          atualizado_em?: string
          codigo_interno?: string | null
          criado_em?: string
          estoque?: number
          estoque_minimo?: number
          id?: string
          nome?: string
          preco?: number | null
          produto_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "variacoes_produto_id_fkey"
            columns: ["produto_id"]
            isOneToOne: false
            referencedRelation: "produtos"
            referencedColumns: ["id"]
          },
        ]
      }
    }
    Views: {
      [_ in never]: never
    }
    Functions: {
      ajustar_estoque_manual: {
        Args: {
          p_justificativa?: string
          p_quantidade: number
          p_tipo: Database["public"]["Enums"]["tipo_movimentacao_estoque"]
          p_variacao_id: string
        }
        Returns: undefined
      }
      e_superadmin: { Args: never; Returns: boolean }
      loja_do_usuario: { Args: never; Returns: string }
      obter_vitrine: { Args: { p_slug: string }; Returns: Json }
      papel_do_usuario: {
        Args: never
        Returns: Database["public"]["Enums"]["papel_usuario"]
      }
      proximo_numero_pedido: { Args: { p_loja_id: string }; Returns: number }
      recalcular_total_pedido: {
        Args: { p_pedido_id: string }
        Returns: undefined
      }
      registrar_acesso_loja: {
        Args: { p_loja_id: string; p_motivo?: string }
        Returns: undefined
      }
      registrar_movimentacao_estoque: {
        Args: {
          p_justificativa?: string
          p_origem: Database["public"]["Enums"]["origem_movimentacao_estoque"]
          p_pedido_id?: string
          p_quantidade: number
          p_tipo: Database["public"]["Enums"]["tipo_movimentacao_estoque"]
          p_variacao_id: string
        }
        Returns: undefined
      }
      tem_permissao: {
        Args: { chave: Database["public"]["Enums"]["chave_permissao"] }
        Returns: boolean
      }
    }
    Enums: {
      chave_permissao:
        | "produtos.ver"
        | "produtos.criar"
        | "produtos.editar"
        | "produtos.excluir"
        | "produtos.alterar_preco"
        | "estoque.ver"
        | "estoque.ajustar"
        | "pedidos.ver_todos"
        | "pedidos.criar"
        | "pedidos.editar"
        | "pedidos.cancelar"
        | "pedidos.dar_desconto"
        | "clientes.ver"
        | "clientes.gerenciar"
        | "relatorios.ver"
        | "relatorios.faturamento"
        | "usuarios.gerenciar"
        | "loja.configurar"
        | "permissoes.gerenciar"
      forma_pagamento:
        | "dinheiro"
        | "pix"
        | "cartao_debito"
        | "cartao_credito"
        | "transferencia"
        | "outro"
      origem_movimentacao_estoque: "manual" | "pedido"
      papel_usuario: "superadmin" | "admin" | "gerente" | "vendedor"
      situacao_loja: "ativa" | "suspensa" | "cancelada"
      status_pedido:
        | "recebido"
        | "em_separacao"
        | "aguardando_pagamento"
        | "a_caminho"
        | "pronto_retirada"
        | "concluido"
        | "cancelado"
      tipo_movimentacao_estoque: "entrada" | "saida" | "ajuste" | "estorno"
    }
    CompositeTypes: {
      [_ in never]: never
    }
  }
}

type DatabaseWithoutInternals = Omit<Database, "__InternalSupabase">

type DefaultSchema = DatabaseWithoutInternals[Extract<keyof Database, "public">]

export type Tables<
  DefaultSchemaTableNameOrOptions extends
    | keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
        DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
      DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])[TableName] extends {
      Row: infer R
    }
    ? R
    : never
  : DefaultSchemaTableNameOrOptions extends keyof (DefaultSchema["Tables"] &
        DefaultSchema["Views"])
    ? (DefaultSchema["Tables"] &
        DefaultSchema["Views"])[DefaultSchemaTableNameOrOptions] extends {
        Row: infer R
      }
      ? R
      : never
    : never

export type TablesInsert<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Insert: infer I
    }
    ? I
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Insert: infer I
      }
      ? I
      : never
    : never

export type TablesUpdate<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Update: infer U
    }
    ? U
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Update: infer U
      }
      ? U
      : never
    : never

export type Enums<
  DefaultSchemaEnumNameOrOptions extends
    | keyof DefaultSchema["Enums"]
    | { schema: keyof DatabaseWithoutInternals },
  EnumName extends (DefaultSchemaEnumNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"]
    : never) = never,
> = DefaultSchemaEnumNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"][EnumName]
  : DefaultSchemaEnumNameOrOptions extends keyof DefaultSchema["Enums"]
    ? DefaultSchema["Enums"][DefaultSchemaEnumNameOrOptions]
    : never

export type CompositeTypes<
  PublicCompositeTypeNameOrOptions extends
    | keyof DefaultSchema["CompositeTypes"]
    | { schema: keyof DatabaseWithoutInternals },
  CompositeTypeName extends (PublicCompositeTypeNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"]
    : never) = never,
> = PublicCompositeTypeNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"][CompositeTypeName]
  : PublicCompositeTypeNameOrOptions extends keyof DefaultSchema["CompositeTypes"]
    ? DefaultSchema["CompositeTypes"][PublicCompositeTypeNameOrOptions]
    : never

export const Constants = {
  public: {
    Enums: {
      chave_permissao: [
        "produtos.ver",
        "produtos.criar",
        "produtos.editar",
        "produtos.excluir",
        "produtos.alterar_preco",
        "estoque.ver",
        "estoque.ajustar",
        "pedidos.ver_todos",
        "pedidos.criar",
        "pedidos.editar",
        "pedidos.cancelar",
        "pedidos.dar_desconto",
        "clientes.ver",
        "clientes.gerenciar",
        "relatorios.ver",
        "relatorios.faturamento",
        "usuarios.gerenciar",
        "loja.configurar",
        "permissoes.gerenciar",
      ],
      forma_pagamento: [
        "dinheiro",
        "pix",
        "cartao_debito",
        "cartao_credito",
        "transferencia",
        "outro",
      ],
      origem_movimentacao_estoque: ["manual", "pedido"],
      papel_usuario: ["superadmin", "admin", "gerente", "vendedor"],
      situacao_loja: ["ativa", "suspensa", "cancelada"],
      status_pedido: [
        "recebido",
        "em_separacao",
        "aguardando_pagamento",
        "a_caminho",
        "pronto_retirada",
        "concluido",
        "cancelado",
      ],
      tipo_movimentacao_estoque: ["entrada", "saida", "ajuste", "estorno"],
    },
  },
} as const
