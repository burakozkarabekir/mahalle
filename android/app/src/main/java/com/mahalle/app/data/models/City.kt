// data/models/City.kt
package com.mahalle.app.data.models

data class City(
    val name: String,
    val neighborhoods: List<String>
) {
    companion object {
        val turkishCities = listOf(
            City("İstanbul", listOf(
                "Kadıköy", "Beşiktaş", "Şişli", "Beyoğlu", "Üsküdar",
                "Bakırköy", "Zeytinburnu", "Fatih", "Eyüpsultan", "Kağıthane"
            )),
            City("Ankara", listOf(
                "Çankaya", "Keçiören", "Yenimahalle", "Mamak", "Sincan",
                "Etimesgut", "Altındağ", "Pursaklar", "Gölbaşı", "Polatlı"
            )),
            City("İzmir", listOf(
                "Konak", "Bornova", "Karşıyaka", "Buca", "Bayraklı",
                "Çiğli", "Gaziemir", "Narlıdere", "Balçova", "Güzelbahçe"
            ))
            // Add more cities as needed
        )
        
        fun findNeighborhoods(forCity: String): List<String> {
            return turkishCities.find { it.name == forCity }?.neighborhoods ?: emptyList()
        }
    }
}

