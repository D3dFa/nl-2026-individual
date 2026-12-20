(require '[clojure.string :as str])

(defn json-string [s]
  (str (char 34)
       (apply str
              (map (fn [ch]
                     (let [n (int ch)]
                       (cond
                         (= n 34) (str (char 92) (char 34))
                         (= n 92) (str (char 92) (char 92))
                         (< n 32) (str (char 92) "u" (format "%04x" n))
                         :else (str ch))))
                   s))
       (char 34)))

(defn row->json [row]
  (let [fields (str/split row #"\t" -1)]
    (when (not= 2 (count fields))
      (throw (ex-info "Expected two TSV fields" {:row row})))
    (let [[name age] fields
          age-number (Long/parseLong age)]
      (when (neg? age-number)
        (throw (ex-info "Negative age" {:row row})))
      (str "{" (json-string "name") ":" (json-string name)
           "," (json-string "age") ":" age-number "}"))))

(defn convert [input output]
  (let [[header & rows] (str/split-lines (slurp input))]
    (when (not= header (str "name" (char 9) "age"))
      (throw (ex-info "Invalid header" {:header header})))
    (spit output (str "[" (str/join "," (map row->json rows)) "]\n"))))

(if (= 2 (count *command-line-args*))
  (apply convert *command-line-args*)
  (do (binding [*out* *err*] (println "Usage: main.clj INPUT OUTPUT"))
      (System/exit 1)))
