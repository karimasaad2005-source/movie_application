import 'package:flutter/material.dart';
import '../../../common/app_color.dart';
import '../model/movie_model.dart';

void showMovieOptionsSheet({
  required BuildContext context,
  required Movie movie,
  required bool isWatchlist,
  required VoidCallback onMoveToHistory,
  required VoidCallback onDelete,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Color(0xFF1E1E1E),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => Padding(
      padding: EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(movie.title, style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 20),
          if (isWatchlist)
            ListTile(
              leading: Icon(Icons.check, color: AppColors.yellowColor),
              title: Text("Mark as Watched"),
              onTap: onMoveToHistory,
            ),
          ListTile(
            leading: Icon(Icons.delete, color: Colors.red),
            title: Text("Remove"),
            onTap: onDelete,
          ),
          SizedBox(height: 10),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
        ],
      ),
    ),
  );
}