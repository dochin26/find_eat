class FoodsController < ApplicationController
    def create
        @result = Result.new(slug: SecureRandom.alphanumeric(12))
        @result.food_id = pick_food_id(exclude_id: params[:exclude_food_id])
        @result.save

        # ご飯変更からの遷移かどうかをパラメータで判定
        if params[:source] == "change"
            redirect_to loading_path(@result.slug, source: "change")
        else
            redirect_to loading_path(@result.slug)
        end
    end

    def loading
        @result = Result.find_by(slug: params[:id])
        if @result.nil?
          flash[:alert] = "そのメニューは存在しません"
          redirect_to root_path
        end
    end

    def show
        @result = Result.find_by(slug: params[:id])
        if @result.nil?
          flash[:alert] = "そのメニューは存在しません"
          redirect_to root_path
        else
          @food = Food.find(@result.food_id)
          prepare_meta_tags(@food)
        end
    end

    private

    # ご飯変更のときは直前の料理を除いて選ぶ（候補が残らない場合は除外しない）
    def pick_food_id(exclude_id: nil)
        candidates = Food.all
        candidates = candidates.where.not(id: exclude_id) if exclude_id.present?
        candidates.order("RANDOM()").pick(:id) || Food.order("RANDOM()").pick(:id)
    end

    def prepare_meta_tags(food)
    ## このimage_urlにMiniMagickで設定したOGPの生成した合成画像を代入する
    image_url = "#{request.base_url}#{view_context.asset_path("foods/#{food.food_image}.png")}"
    set_meta_tags og: {
                    site_name: "！",
                    title: "今日は#{food.name}にしようかな！",
                    description: "食事ルーレットで今日のご飯を決めよう！",
                    type: "website",
                    url: request.original_url,
                    image: image_url,
                    locale: "ja-JP"
                  },
                  twitter: {
                    card: "summary_large_image",
                    site: "@https://x.com/dochin26",
                    image: image_url
                  }
  end
end
