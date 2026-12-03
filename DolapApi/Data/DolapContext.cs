using DolapApi.Models;
using Microsoft.EntityFrameworkCore;

namespace DolapApi.Data;

public class DolapContext : DbContext
{
    public DolapContext(DbContextOptions<DolapContext> options) : base(options)
    {
    }

    public DbSet<Parca> Parcalar => Set<Parca>();
    public DbSet<KayitliKombin> Kombinler => Set<KayitliKombin>();
}
